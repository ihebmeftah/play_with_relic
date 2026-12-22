import 'dart:async';
import 'dart:convert';

import 'package:relic/relic.dart';
import 'package:web_socket/web_socket.dart';

import '../core/exceptions/app_exception.dart';
import '../core/security/token_service.dart';
import '../dtos/inbox/inbox_response_dtos.dart';
import '../entities/account_ref.dart';
import '../entities/inbox_event.dart';
import '../services/inbox_publisher.dart';

/// Close code for "authenticate again" (missing, invalid or expired
/// token). Clients refresh their token and reconnect.
const wsUnauthorized = 4401;

/// Realtime inbox over WebSockets: `GET /api/v1/inbox/ws`.
///
/// Browsers can't set headers on a WebSocket, and a token in the URL ends
/// up in logs, so the client authenticates with its first frame:
/// `{"type": "auth", "token": "<access token>"}` → `{"type": "ready"}`.
/// No auth within [authTimeout] → closed with [wsUnauthorized]. The token
/// is re-checked every [recheckEvery]; once it expires the socket is
/// closed with [wsUnauthorized] too. `{"type": "ping"}` → `{"type":
/// "pong"}`.
///
/// Server → client: `{"type": "message", "data": <Message>}` and
/// `{"type": "read", "data": {reader, sender, messageIds, readAt}}`.
///
/// Connections live in this isolate's memory: run the server with one
/// isolate (the default), or put a broker between isolates.
class InboxHub implements InboxPublisher {
  InboxHub(
    this._tokens, {
    this.authTimeout = const Duration(seconds: 10),
    this.recheckEvery = const Duration(seconds: 30),
  });

  final TokenService _tokens;
  final Duration authTimeout;
  final Duration recheckEvery;
  final _sockets = <String, Set<RelicWebSocket>>{};

  /// Open, authenticated sockets (all accounts).
  int get connectionCount =>
      _sockets.values.fold(0, (sum, set) => sum + set.length);

  /// The route handler. Any origin is allowed: authentication is a token
  /// in the first frame, never a cookie, so another site can't ride on a
  /// visitor's session.
  WebSocketUpgrade upgrade(Request req) =>
      WebSocketUpgrade(_accept, allowAnyOrigin: true);

  void _accept(RelicWebSocket ws) {
    ws.pingInterval = const Duration(seconds: 25);
    AccountRef? account;
    Timer? recheck;
    final authTimer = Timer(authTimeout, () {
      if (account == null) {
        ws.tryClose(wsUnauthorized, 'Authentication timeout');
      }
    });

    void cleanup() {
      authTimer.cancel();
      recheck?.cancel();
      final key = account?.key;
      if (key == null) return;
      final set = _sockets[key];
      set?.remove(ws);
      if (set != null && set.isEmpty) _sockets.remove(key);
    }

    unawaited(ws.done.then((_) => cleanup()));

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
        case 'auth' when account == null:
          final token = frame['token'];
          final AuthClaims claims;
          try {
            if (token is! String) throw const UnauthorizedException();
            claims = _tokens.verify(token);
          } on UnauthorizedException catch (e) {
            ws.tryClose(wsUnauthorized, e.message);
            return;
          }
          final me = AccountRef(role: claims.role, id: claims.id);
          account = me;
          authTimer.cancel();
          (_sockets[me.key] ??= {}).add(ws);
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
        case 'ping':
          _send(ws, {'type': 'pong'});
        case _ when account == null:
          ws.tryClose(wsUnauthorized, 'Authenticate first');
        default:
          _send(ws, {'type': 'error', 'message': 'Unknown frame type'});
      }
    }, onDone: cleanup);
  }

  @override
  void publish(InboxEvent event) {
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
    });
    for (final account in event.audience) {
      for (final ws in [...?_sockets[account.key]]) {
        ws.trySendText(frame);
      }
    }
  }

  static void _send(RelicWebSocket ws, Map<String, Object?> frame) =>
      ws.trySendText(jsonEncode(frame));
}
