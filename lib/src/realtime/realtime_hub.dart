import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:relic/relic.dart';
import 'package:web_socket/web_socket.dart';

import '../core/exceptions/app_exception.dart';
import '../core/messaging/message_bus.dart';
import '../core/security/token_service.dart';
import '../dtos/inbox/inbox_response_dtos.dart';
import '../entities/account_ref.dart';
import '../entities/realtime_event.dart';
import '../entities/role.dart';
import '../services/realtime.dart';

/// Close code for "authenticate again" (missing, invalid or expired
/// token). Clients refresh their token and reconnect.
const wsUnauthorized = 4401;

/// Close code for "this account is deactivated": clients sign out and
/// don't reconnect.
const wsDeactivated = 4403;

/// Close code for "this session was ended from another device" (or by a
/// password change): clients sign out and don't reconnect.
const wsSessionRevoked = 4410;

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
/// Server → client: `message`, `messageDeleted`, `read`, `presence` (`{account, online,
/// lastSeenAt}`), `deactivated` (then the socket closes with
/// [wsDeactivated]), `sessions` (`{reason: created|revoked, device,
/// location}`: the account's session list changed) and `sessionRevoked`
/// (then the socket closes with [wsSessionRevoked]), and `account` (the
/// account itself was changed by its admin: reload `/auth/me`).
///
/// An account is online while it has at least one open, authenticated
/// socket on any server; [presence] hears when the first opens and the
/// last closes.
///
/// **Several servers:** sockets live in this process's memory, so every
/// event goes through [bus] (Redis pub/sub) as a ready-made delivery
/// (`{to, frame, close?, sessions?}`) and each server writes it to the
/// sockets it holds. With a distributed bus the hubs also share presence:
/// each announces its connects/disconnects and a snapshot every
/// [heartbeatEvery]; a server silent for [serverTimeout] (crashed) is
/// forgotten, and the first live server (lowest id) reports its accounts
/// offline. With [LocalMessageBus] (default) everything stays in-process.
class RealtimeHub implements RealtimePublisher, PresenceRegistry {
  RealtimeHub(
    this._tokens, {
    MessageBus? bus,
    this.authTimeout = const Duration(seconds: 10),
    this.recheckEvery = const Duration(seconds: 30),
    this.heartbeatEvery = const Duration(seconds: 10),
    this.serverTimeout = const Duration(seconds: 35),
    DateTime Function()? now,
  }) : _bus = bus ?? LocalMessageBus(),
       _now = now ?? DateTime.now,
       serverId = _randomId() {
    _busSubscription = _bus.messages.listen(_onBus);
    if (_bus.distributed) {
      _heartbeat = Timer.periodic(heartbeatEvery, (_) => _beat());
      _announce({'k': 'hello'});
    }
  }

  final TokenService _tokens;
  final MessageBus _bus;
  final DateTime Function() _now;
  final Duration authTimeout;
  final Duration recheckEvery;
  final Duration heartbeatEvery;
  final Duration serverTimeout;

  /// This process, among the servers sharing [_bus].
  final String serverId;
  late final StreamSubscription<String> _busSubscription;
  Timer? _heartbeat;
  final _sockets = <String, Set<RelicWebSocket>>{};

  /// Other servers' online accounts: server → account key → session ids
  /// (one entry per socket), with when we last heard from that server.
  final _remote =
      <String, ({Map<String, List<int?>> online, DateTime seenAt})>{};

  /// The session each authenticated socket was opened with.
  final _sessionOf = Expando<int>('sessionId');

  /// Presence rules (connect checks, last seen, broadcasts). Set once at
  /// startup; without it every authenticated account may connect.
  PresenceListener? presence;

  /// Per-connection check of the token's account and session
  /// (`AuthService.ensureActive`), on connect and every [recheckEvery].
  /// Set once at startup. A [SessionEndedException] closes the socket with
  /// [wsSessionRevoked], any other 401 with [wsUnauthorized].
  Future<void> Function(AuthClaims claims)? ensureActive;

  /// Open, authenticated sockets (all accounts).
  int get connectionCount =>
      _sockets.values.fold(0, (sum, set) => sum + set.length);

  @override
  bool isOnline(AccountRef account) =>
      _sockets.containsKey(account.key) ||
      _remote.values.any((r) => r.online.containsKey(account.key));

  @override
  Set<int> onlineSessions(AccountRef account) => {
    for (final ws in [...?_sockets[account.key]]) ?_sessionOf[ws],
    for (final r in _remote.values) ...?r.online[account.key]?.nonNulls,
  };

  /// Stops sharing presence and tells the other servers this one is gone
  /// (its accounts go offline at once instead of after [serverTimeout]).
  Future<void> close() async {
    _heartbeat?.cancel();
    if (_bus.distributed) _announce({'k': 'bye'});
    await _busSubscription.cancel();
  }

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
      if (set.isEmpty) _sockets.remove(me.key);
      _announce({'k': 'disc', 'a': me.key, 's': _sessionOf[ws]});
      if (!isOnline(me)) _notify(() => presence?.disconnected(me));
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
      if (!await _stillActive(ws, claims)) return;
      if (ws.isClosed) return;
      account = me;
      _sessionOf[ws] = claims.sessionId;
      authTimer.cancel();
      final first = !isOnline(me);
      (_sockets[me.key] ??= {}).add(ws);
      _announce({'k': 'conn', 'a': me.key, 's': claims.sessionId});
      recheck = Timer.periodic(recheckEvery, (_) {
        try {
          _tokens.verify(token);
        } on UnauthorizedException catch (e) {
          ws.tryClose(wsUnauthorized, e.message);
          return;
        }
        unawaited(_stillActive(ws, claims));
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
    final (frame, close, sessions) = switch (event) {
      AccountDeactivated() => (
        {'type': 'deactivated'},
        (wsDeactivated, 'Account deactivated'),
        null,
      ),
      SessionsRevoked(:final sessionIds) => (
        {'type': 'sessionRevoked'},
        (wsSessionRevoked, 'Session ended'),
        sessionIds,
      ),
      _ => (_frame(event), null, null),
    };
    _bus.publish(
      jsonEncode({
        'k': 'deliver',
        'to': [for (final a in event.audience) a.key],
        'frame': jsonEncode(frame),
        if (close != null) 'close': [close.$1, close.$2],
        if (sessions != null) 'sessions': [...sessions],
      }),
    );
  }

  static Map<String, Object?> _frame(RealtimeEvent event) => switch (event) {
    MessageSent(:final message) => {
      'type': 'message',
      'data': MessageResponseDto.fromEntity(message).toJson(),
    },
    MessageDeleted(:final message) => {
      'type': 'messageDeleted',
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
    SessionsChanged(:final reason, :final device, :final location) => {
      'type': 'sessions',
      'data': {'reason': reason.name, 'device': device, 'location': location},
    },
    AccountUpdated() => {'type': 'account'},
    AccountDeactivated() ||
    SessionsRevoked() => throw StateError('handled by publish'),
  };

  // ------------------------------------------------------------- the bus

  void _announce(Map<String, Object?> message) {
    if (!_bus.distributed) return;
    _bus.publish(jsonEncode({...message, 'srv': serverId}));
  }

  void _onBus(String raw) {
    final Map<String, Object?> m;
    try {
      m = jsonDecode(raw) as Map<String, Object?>;
    } catch (_) {
      return;
    }
    if (m['k'] == 'deliver') {
      _deliver(m);
      return;
    }
    final server = m['srv'];
    if (server is! String || server == serverId) return;
    switch (m['k']) {
      case 'hello':
        _beat();
      case 'snap':
        final online = <String, List<int?>>{
          for (final MapEntry(:key, :value)
              in (m['online'] as Map<String, Object?>? ?? {}).entries)
            key: [for (final s in value as List) s as int?],
        };
        _remote[server] = (online: online, seenAt: _now());
      case 'conn':
        final r = _seen(server);
        (r.online[m['a'] as String] ??= []).add(m['s'] as int?);
      case 'disc':
        final r = _seen(server);
        final key = m['a'] as String;
        final sessions = r.online[key];
        if (sessions != null) {
          sessions.remove(m['s'] as int?);
          if (sessions.isEmpty) r.online.remove(key);
        }
      case 'bye':
        _forget({server});
    }
  }

  ({Map<String, List<int?>> online, DateTime seenAt}) _seen(String server) {
    final r = _remote[server];
    return _remote[server] = (online: r?.online ?? {}, seenAt: _now());
  }

  void _deliver(Map<String, Object?> m) {
    final frame = m['frame'] as String;
    final close = m['close'] as List?;
    final sessions = (m['sessions'] as List?)?.cast<int>().toSet();
    for (final key in (m['to'] as List).cast<String>()) {
      for (final ws in [...?_sockets[key]]) {
        if (sessions != null && !sessions.contains(_sessionOf[ws])) continue;
        ws.trySendText(frame);
        if (close != null) ws.tryClose(close[0] as int, close[1] as String);
      }
    }
  }

  /// Heartbeat: share our sockets, drop servers that went silent.
  void _beat() {
    _announce({
      'k': 'snap',
      'online': {
        for (final MapEntry(:key, :value) in _sockets.entries)
          key: [for (final ws in value) _sessionOf[ws]],
      },
    });
    final cutoff = _now().subtract(serverTimeout);
    _forget({
      for (final MapEntry(:key, :value) in _remote.entries)
        if (value.seenAt.isBefore(cutoff)) key,
    });
  }

  /// Removes [servers]; accounts that are now offline everywhere are
  /// reported once, by the live server with the lowest id.
  void _forget(Set<String> servers) {
    if (servers.isEmpty) return;
    final accounts = {
      for (final s in servers) ...?_remote.remove(s)?.online.keys,
    };
    final leader = [
      serverId,
      ..._remote.keys,
    ].reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    if (leader != serverId) return;
    for (final key in accounts) {
      final account = _parseKey(key);
      if (account != null && !isOnline(account)) {
        _notify(() => presence?.disconnected(account));
      }
    }
  }

  static AccountRef? _parseKey(String key) {
    if (key.split(':') case [final role, final id]) {
      final r = Role.values.where((v) => v.name == role).firstOrNull;
      final n = int.tryParse(id);
      if (r != null && n != null) return AccountRef(role: r, id: n);
    }
    return null;
  }

  static String _randomId() {
    final random = Random.secure();
    return List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  /// Runs [ensureActive]; closes [ws] and returns `false` if it refuses.
  Future<bool> _stillActive(RelicWebSocket ws, AuthClaims claims) async {
    final check = ensureActive;
    if (check == null) return true;
    try {
      await check(claims);
      return true;
    } on SessionEndedException catch (e) {
      await ws.tryClose(wsSessionRevoked, e.message);
    } on UnauthorizedException catch (e) {
      await ws.tryClose(wsUnauthorized, e.message);
    } catch (_) {
      // Database hiccup: keep the socket, the next check decides.
      return true;
    }
    return false;
  }

  /// Runs a presence callback without letting its errors reach the socket.
  static void _notify(Future<void>? Function() call) {
    unawaited(Future(() => call()).catchError((Object _) {}));
  }

  static void _send(RelicWebSocket ws, Map<String, Object?> frame) =>
      ws.trySendText(jsonEncode(frame));
}
