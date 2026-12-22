import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/token_refresher.dart';
import '../../../core/storage/token_storage.dart';
import '../models/inbox.dart';

/// State of the realtime connection.
enum InboxSocketStatus { offline, connecting, live }

/// Opens a WebSocket to [uri] (swapped in tests).
typedef SocketConnector = WebSocketChannel Function(Uri uri);

/// Realtime inbox client for `GET /api/v1/inbox/ws`.
///
/// [start] connects and keeps connecting (exponential backoff up to 30 s)
/// until [stop]. The first frame authenticates with the saved access
/// token (never in the URL). Close code 4401 (missing/expired token) →
/// one refresh via [TokenRefresher] → reconnect; a rejected refresh stops
/// (the REST layer then ends the session).
class InboxSocket {
  InboxSocket({
    required String apiBaseUrl,
    required this._tokens,
    required this._refresher,
    this._logger,
    SocketConnector? connect,
  }) : _uri = socketUri(apiBaseUrl),
       _connect = connect ?? WebSocketChannel.connect;

  static const unauthorizedCode = 4401;

  /// The account was deactivated: emit [AccountDeactivated], stop.
  static const deactivatedCode = 4403;

  /// This session was ended from another device: emit [SessionRevoked],
  /// stop.
  static const sessionRevokedCode = 4410;

  final Uri _uri;
  final TokenStorage _tokens;
  final TokenRefresher _refresher;
  final Logger? _logger;
  final SocketConnector _connect;

  final _events = StreamController<InboxEvent>.broadcast();
  final _status = StreamController<InboxSocketStatus>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _sub;
  Timer? _retry;
  Timer? _ping;
  var _attempt = 0;
  var _running = false;
  var _current = InboxSocketStatus.offline;

  /// `ws(s)://host/api/v1/inbox/ws` for an `http(s)` API base URL.
  static Uri socketUri(String apiBaseUrl) {
    final base = Uri.parse(apiBaseUrl);
    return base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      path: '${base.path}/api/v1/inbox/ws',
    );
  }

  /// Messages and "seen" receipts, as they happen.
  Stream<InboxEvent> get events => _events.stream;

  /// Connection changes; [status] is the current value.
  Stream<InboxSocketStatus> get statusChanges => _status.stream;
  InboxSocketStatus get status => _current;

  /// Connects (no-op if already running).
  void start() {
    if (_running) return;
    _running = true;
    _attempt = 0;
    unawaited(_open());
  }

  /// Disconnects and stops reconnecting (sign-out).
  Future<void> stop() async {
    _running = false;
    _retry?.cancel();
    await _teardown();
    // A start() during the teardown owns the status now.
    if (!_running) _setStatus(InboxSocketStatus.offline);
  }

  Future<void> _open() async {
    if (!_running) return;
    _setStatus(InboxSocketStatus.connecting);
    final token = (await _tokens.read())?.accessToken;
    if (!_running) return;
    if (token == null) return _scheduleRetry();
    try {
      final channel = _connect(_uri);
      _channel = channel;
      await channel.ready;
      if (!_running || _channel != channel) return;
      channel.sink.add(jsonEncode({'type': 'auth', 'token': token}));
      _sub = channel.stream.listen(
        _onFrame,
        onDone: () => _onClosed(channel.closeCode),
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (e) {
      _logger?.d('inbox socket: connect failed ($e)');
      _scheduleRetry();
    }
  }

  void _onFrame(Object? raw) {
    if (raw is! String) return;
    final Map<String, dynamic> frame;
    try {
      frame = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (frame['type'] == 'ready') {
      _attempt = 0;
      _setStatus(InboxSocketStatus.live);
      _ping?.cancel();
      _ping = Timer.periodic(const Duration(seconds: 25), (_) {
        _channel?.sink.add(jsonEncode({'type': 'ping'}));
      });
      return;
    }
    if (InboxEvent.tryParse(frame) case final event?) {
      // The close (4403 / 4410) that follows `deactivated` /
      // `sessionRevoked` reports it, once.
      if (event is! AccountDeactivated && event is! SessionRevoked) {
        _events.add(event);
      }
    }
  }

  Future<void> _onClosed(int? code) async {
    await _teardown();
    if (!_running) return;
    if (code == deactivatedCode) {
      _events.add(const AccountDeactivated());
      await stop();
      return;
    }
    if (code == sessionRevokedCode) {
      _events.add(const SessionRevoked());
      await stop();
      return;
    }
    _setStatus(InboxSocketStatus.connecting);
    if (code == unauthorizedCode) {
      try {
        await _refresher.refresh();
      } on DioException catch (e) {
        if (e.response != null) {
          // The session is over; the REST layer signs the user out.
          await stop();
          return;
        }
      } catch (_) {
        await stop();
        return;
      }
    }
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (!_running) return;
    _setStatus(InboxSocketStatus.connecting);
    final seconds = [1, 2, 5, 10, 20, 30][_attempt.clamp(0, 5)];
    _attempt++;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: seconds), () => unawaited(_open()));
  }

  Future<void> _teardown() async {
    _ping?.cancel();
    final sub = _sub;
    final channel = _channel;
    _sub = null;
    _channel = null;
    await sub?.cancel();
    try {
      await channel?.sink.close();
    } catch (_) {}
  }

  void _setStatus(InboxSocketStatus s) {
    if (s == _current) return;
    _current = s;
    _status.add(s);
  }

  Future<void> dispose() async {
    await stop();
    await _events.close();
    await _status.close();
  }
}
