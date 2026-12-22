import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/storage/token_storage.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/inbox/data/inbox_socket.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../support/fakes.dart';

class FakeSink implements WebSocketSink {
  final sent = <Map<String, dynamic>>[];
  var closed = false;

  @override
  void add(Object? data) =>
      sent.add(jsonDecode(data! as String) as Map<String, dynamic>);

  @override
  Future<void> close([int? closeCode, String? closeReason]) async =>
      closed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// One fake connection: the test plays the server.
class FakeChannel implements WebSocketChannel {
  FakeChannel(this.uri);

  final Uri uri;
  final _server = StreamController<Object?>();
  final FakeSink fakeSink = FakeSink();
  int? _closeCode;

  void serverSend(Map<String, Object?> frame) => _server.add(jsonEncode(frame));

  Future<void> serverClose(int code) {
    _closeCode = code;
    return _server.close();
  }

  @override
  Stream<Object?> get stream => _server.stream;

  @override
  WebSocketSink get sink => fakeSink;

  @override
  Future<void> get ready async {}

  @override
  int? get closeCode => _closeCode;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late TokenStorage tokens;
  late FakeTokenRefresher refresher;
  late List<FakeChannel> channels;
  late InboxSocket socket;

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  Future<void> saveToken(String token) => tokens.save(
    StoredTokens(
      accessToken: token,
      refreshToken: 'r',
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    ),
  );

  setUp(() async {
    tokens = memoryTokenStorage();
    await saveToken('access-1');
    refresher = FakeTokenRefresher(tokens);
    channels = [];
    socket = InboxSocket(
      apiBaseUrl: 'http://localhost:8080',
      tokens: tokens,
      refresher: refresher,
      connect: (uri) {
        final c = FakeChannel(uri);
        channels.add(c);
        return c;
      },
    );
  });

  tearDown(() => socket.dispose());

  test('socketUri maps http(s) to ws(s)', () {
    expect(
      InboxSocket.socketUri('https://api.example.com').toString(),
      'wss://api.example.com/api/v1/inbox/ws',
    );
    expect(
      InboxSocket.socketUri('http://localhost:8080').toString(),
      'ws://localhost:8080/api/v1/inbox/ws',
    );
  });

  test('authenticates with the first frame, then streams events', () async {
    final statuses = <InboxSocketStatus>[];
    socket.statusChanges.listen(statuses.add);
    final events = <InboxEvent>[];
    socket.events.listen(events.add);

    socket.start();
    await pump();
    await pump();
    final channel = channels.single;
    expect(channel.uri.path, '/api/v1/inbox/ws');
    expect(channel.uri.query, isEmpty); // no token in the URL
    expect(channel.fakeSink.sent.single, {'type': 'auth', 'token': 'access-1'});

    channel.serverSend({
      'type': 'ready',
      'data': {'role': 'admin', 'id': 1},
    });
    channel.serverSend({
      'type': 'message',
      'data': {
        'id': 7,
        'sender': {'role': 'user', 'id': 5},
        'recipient': {'role': 'admin', 'id': 1},
        'body': 'Hello',
        'createdAt': '2026-01-01T10:00:00Z',
        'readAt': null,
      },
    });
    await pump();
    expect(socket.status, InboxSocketStatus.live);
    expect(statuses, [InboxSocketStatus.connecting, InboxSocketStatus.live]);
    expect((events.single as MessageReceived).message.body, 'Hello');
  });

  test('4401 refreshes the token and reconnects with it', () async {
    refresher.onRefresh = () async {
      await saveToken('access-2');
      return {};
    };
    socket.start();
    await pump();
    await pump();
    await channels.single.serverClose(InboxSocket.unauthorizedCode);
    await pump();
    expect(refresher.calls, 1);

    // First retry waits one second.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(channels, hasLength(2));
    expect(channels.last.fakeSink.sent.single['token'], 'access-2');
  });

  test('a rejected refresh stops reconnecting', () async {
    refresher.onRefresh = () async => throw DioException(
      requestOptions: RequestOptions(path: '/refresh'),
      response: Response(
        requestOptions: RequestOptions(path: '/refresh'),
        statusCode: 401,
      ),
    );
    socket.start();
    await pump();
    await pump();
    await channels.single.serverClose(InboxSocket.unauthorizedCode);
    await pump();
    await pump();
    expect(socket.status, InboxSocketStatus.offline);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(channels, hasLength(1));
  });

  test('stop closes the channel and never reconnects', () async {
    socket.start();
    await pump();
    await pump();
    await socket.stop();
    expect(channels.single.fakeSink.closed, isTrue);
    expect(socket.status, InboxSocketStatus.offline);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(channels, hasLength(1));
  });

  test('presence frames become PresenceUpdate events', () async {
    final events = <InboxEvent>[];
    socket.events.listen(events.add);
    socket.start();
    await pump();
    await pump();
    channels.single.serverSend({
      'type': 'presence',
      'data': {
        'account': {'role': 'user', 'id': 5},
        'online': false,
        'lastSeenAt': '2026-12-22T09:00:00Z',
      },
    });
    await pump();
    final update = events.single as PresenceUpdate;
    expect(update.account, const AccountRef(role: UserRole.user, id: 5));
    expect(update.online, isFalse);
    expect(update.lastSeenAt, DateTime.utc(2026, 12, 22, 9));
  });

  test('deactivated + 4403: one event, then stop for good', () async {
    final events = <InboxEvent>[];
    socket.events.listen(events.add);
    socket.start();
    await pump();
    await pump();
    channels.single.serverSend({'type': 'deactivated'});
    await channels.single.serverClose(InboxSocket.deactivatedCode);
    await pump();
    await pump();
    expect(events.whereType<AccountDeactivated>(), hasLength(1));
    expect(socket.status, InboxSocketStatus.offline);
    expect(refresher.calls, 0);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(channels, hasLength(1));
  });

  test('sessionRevoked + 4410: one event, then stop for good', () async {
    final events = <InboxEvent>[];
    socket.events.listen(events.add);
    socket.start();
    await pump();
    await pump();
    channels.single.serverSend({'type': 'sessionRevoked'});
    await channels.single.serverClose(InboxSocket.sessionRevokedCode);
    await pump();
    await pump();
    expect(events.whereType<SessionRevoked>(), hasLength(1));
    expect(socket.status, InboxSocketStatus.offline);
    expect(refresher.calls, 0);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(channels, hasLength(1));
  });

  test('sessions frame becomes a SessionsChanged event', () async {
    final events = <InboxEvent>[];
    socket.events.listen(events.add);
    socket.start();
    await pump();
    await pump();
    channels.single.serverSend({
      'type': 'sessions',
      'data': {
        'reason': 'created',
        'device': 'Firefox on Windows',
        'location': 'Tunis, Tunisia',
      },
    });
    channels.single.serverSend({
      'type': 'sessions',
      'data': {'reason': 'revoked', 'device': null, 'location': null},
    });
    await pump();
    final changes = events.whereType<SessionsChanged>().toList();
    expect(changes, hasLength(2));
    expect(changes[0].reason, SessionsChangeReason.created);
    expect(changes[0].device, 'Firefox on Windows');
    expect(changes[0].location, 'Tunis, Tunisia');
    expect(changes[1].reason, SessionsChangeReason.revoked);
    expect(changes[1].device, isNull);
  });

  test('account frame becomes an AccountChanged event', () async {
    final events = <InboxEvent>[];
    socket.events.listen(events.add);
    socket.start();
    await pump();
    await pump();
    channels.single.serverSend({'type': 'account'});
    await pump();
    expect(events.whereType<AccountChanged>(), hasLength(1));
    expect(socket.status, isNot(InboxSocketStatus.offline)); // keeps running
  });
}
