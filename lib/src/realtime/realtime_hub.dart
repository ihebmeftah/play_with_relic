import 'dart:async';
import 'dart:convert';

import 'package:relic/relic.dart';
import 'package:web_socket/web_socket.dart';

import '../core/exceptions/app_exception.dart';
import '../core/security/token_service.dart';
import '../dtos/inbox/inbox_response_dtos.dart';
import '../entities/account_ref.dart';
import '../entities/realtime_event.dart';
import '../services/realtime.dart';

/// Close code for "authenticate again" (missing, invalid or expired
/// token). Clients refresh their token and reconnect.
const wsUnauthorized = 4401;

/// Close code for "this account is deactivated": clients sign out and
/// don't reconnect.
const wsDeactivated = 4403;

/// The app's realtime socket: `GET /api/v1/inbox/ws`. Carries inbox
/// messages, "seen" receipts, presence and deactivation.
///
/// Browsers can't set headers on a WebSocket, and a token in the URL ends
/// up in logs, so the client authenticates with its first frame:
/// `{"type": "auth", "token": "<access token>"}` → `{"type": "ready"}`.
/// No auth within [authTimeout], or a bad token → closed with
/// [wsUnauthorized]; a deactivated account → [wsDeactivated]. The token is
/// re-checked every [recheckEvery]. `{"type": "ping"}` → `{"type": "pong"}`.
///
/// Server → client: `message`, `read`, `presence` (`{account, online,
/// lastSeenAt}`) and `deactivated` (then the socket closes with
/// [wsDeactivated]).
///
/// An account is online while it has at least one open, authenticated
/// socket; [presence] hears when the first opens and the last closes.
/// Connections live in this isolate's memory: run the server with one
/// isolate (the default), or put a broker between isolates.
class RealtimeHub implements RealtimePublisher, PresenceRegistry {
  RealtimeHub(
    this._tokens, {
    this.authTimeout = const Duration(seconds: 10),
    this.recheckEvery = const Duration(seconds: 30),
  });

  final TokenService _tokens;
  final Duration authTimeout;
  final Duration recheckEvery;
  final _sockets = <String, Set<RelicWebSocket>>{};

  /// Presence rules (connect checks, last seen, broadcasts). Set once at
  /// startup; without it every authenticated account may connect.
  PresenceListener? presence;

  /// Open, authenticated sockets (all accounts).
  int get connectionCount =>
      _sockets.values.fold(0, (sum, set) => sum + set.length);

  @override
  bool isOnline(AccountRef account) => _sockets.containsKey(account.key);

  /// The route handler. Any origin is allowed: authentication is a token
  /// in the first frame, never a cookie, so another site can't ride on a
  /// visitor's session.
  WebSocketUpgrade upgrade(Request req) =>
      WebSocketUpgrade(_accept, allowAnyOrigin: true);

  void _accept(RelicWebSocket ws) {
    ws.pingInterval = const Duration(seconds: 25);
    AccountRef? account;
    var authenticating = false;
    Timer? recheck;
    final authTimer = Timer(authTimeout, () {
      if (account == null) {
        ws.tryClose(wsUnauthorized, 'Authentication timeout');
      }
    });

    void cleanup() {
      authTimer.cancel();
      recheck?.cancel();
      final me = account;
      if (me == null) return;
      account = null;
      final set = _sockets[me.key];
      if (set == null || !set.remove(ws)) return;
      if (set.isEmpty) {
        _sockets.remove(me.key);
        _notify(() => presence?.disconnected(me));
      }
    }

    unawaited(ws.done.then((_) => cleanup()));

    Future<void> authenticate(Object? token) async {
      final AuthClaims claims;
      try {
        if (token is! String) throw const UnauthorizedException();
        claims = _tokens.verify(token);
      } on UnauthorizedException catch (e) {
        await ws.tryClose(wsUnauthorized, e.message);
        return;
      }
      final me = AccountRef(role: claims.role, id: claims.id);
      final listener = presence;
      if (listener != null && !await listener.canConnect(me)) {
        await ws.tryClose(wsDeactivated, 'Account deactivated');
        return;
      }
      if (ws.isClosed) return;
      account = me;
      authTimer.cancel();
      final set = _sockets[me.key] ??= {};
      final first = set.isEmpty;
      set.add(ws);
      recheck = Timer.periodic(recheckEvery, (_) {
        try {
          _tokens.verify(token);
        } on UnauthorizedException catch (e) {
          ws.tryClose(wsUnauthorized, e.message);
        }
      });
      _send(ws, {
        'type': 'ready',
        'data': AccountRefDto.fromEntity(me).toJson(),
      });
      if (first) _notify(() => presence?.connected(me));
    }

    ws.events.listen((event) {
      if (event is! TextDataReceived) return;
      final Map<String, Object?> frame;
      try {
        frame = jsonDecode(event.text) as Map<String, Object?>;
      } catch (_) {
        _send(ws, {'type': 'error', 'message': 'Expected a JSON object'});
        return;
      }
      switch (frame['type']) {
        case 'auth' when account == null && !authenticating:
          authenticating = true;
          unawaited(
            authenticate(frame['token'])
                .whenComplete(() => authenticating = false),
          );
        case 'ping':
          _send(ws, {'type': 'pong'});
        case _ when account == null:
          if (!authenticating) {
            ws.tryClose(wsUnauthorized, 'Authenticate first');
          }
        default:
          _send(ws, {'type': 'error', 'message': 'Unknown frame type'});
      }
    }, onDone: cleanup);
  }

  @override
  void publish(RealtimeEvent event) {
    if (event is AccountDeactivated) {
      final frame = jsonEncode({'type': 'deactivated'});
      for (final ws in [...?_sockets[event.account.key]]) {
        ws.trySendText(frame);
        ws.tryClose(wsDeactivated, 'Account deactivated');
      }
      return;
    }
    final frame = jsonEncode(switch (event) {
      MessageSent(:final message) => {
        'type': 'message',
        'data': MessageResponseDto.fromEntity(message).toJson(),
      },
      MessagesRead(:final reader, :final sender, :final messageIds) => {
        'type': 'read',
        'data': {
          'reader': AccountRefDto.fromEntity(reader).toJson(),
          'sender': AccountRefDto.fromEntity(sender).toJson(),
          'messageIds': messageIds,
          'readAt': event.readAt.toUtc().toIso8601String(),
        },
      },
      PresenceChanged(:final account, :final online, :final lastSeenAt) => {
        'type': 'presence',
        'data': {
          'account': AccountRefDto.fromEntity(account).toJson(),
          'online': online,
          'lastSeenAt': lastSeenAt?.toUtc().toIso8601String(),
        },
      },
      AccountDeactivated() => throw StateError('handled above'),
    });
    for (final account in event.audience) {
      for (final ws in [...?_sockets[account.key]]) {
        ws.trySendText(frame);
      }
    }
  }

  /// Runs a presence callback without letting its errors reach the socket.
  static void _notify(Future<void>? Function() call) {
    unawaited(Future(() => call()).catchError((Object _) {}));
  }

  static void _send(RelicWebSocket ws, Map<String, Object?> frame) =>
      ws.trySendText(jsonEncode(frame));
}
