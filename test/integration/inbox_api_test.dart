import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
/// Inbox REST + WebSocket against the real test DB (`make db-up`).
void main() {
  const config = AppConfig(
    logRequests: false,
    auth: AuthConfig(
      bcryptCost: 4, // fast hashing in tests
      adminEmail: 'admin@test.io',
      adminPassword: 'admin-pass-1',
    ),
  );

  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  late String adminToken;
  final client = HttpClient();

  Future<(int, Map<String, dynamic>?, HttpHeaders)> send(
    String method,
    String path, {
    Object? json,
    String? token,
  }) async {
    final req = await client.openUrl(method, base.resolve(path));
    if (token != null) req.headers.set('authorization', 'Bearer $token');
    if (json != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(json));
    }
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    return (
      res.statusCode,
      text.isEmpty ? null : jsonDecode(text) as Map<String, dynamic>,
      res.headers,
    );
  }

  Future<String> login(String email, String password) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/auth/login',
      json: {'email': email, 'password': password},
    );
    expect(status, 200, reason: 'login as $email');
    return body!['data']['accessToken'] as String;
  }

  /// An admin ([token], default the bootstrap admin) creates a user and
  /// returns (id, the user's token).
  Future<(int, String)> createUser(String email, {String? token}) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': email, 'password': 'user-pass-1'},
      token: token ?? adminToken,
    );
    expect(status, 201);
    return (body!['data']['id'] as int, await login(email, 'user-pass-1'));
  }

  setUpAll(() async {
    final dbConfig = AppConfig.load().database.forTests();
    database = openDatabase(dbConfig);
    if (!await database.ping()) {
      fail(
        'PostgreSQL test DB "${dbConfig.name}" unreachable at '
        '${dbConfig.host}:${dbConfig.port}. Run `make db-up` first.',
      );
    }
    await migrateDatabase(database);
  });

  setUp(() async {
    await database.session.run(
      'TRUNCATE refresh_tokens, messages, tasks, projects, users, departments, admins '
      'RESTART IDENTITY CASCADE',
    );
    await bootstrapAdmin(config, database);
    app = buildApp(config, database: database);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
    adminToken = await login('admin@test.io', 'admin-pass-1');
  });

  tearDown(() => app.close());
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  /// A socket that authenticated as [token]; frames arrive in [frames].
  Future<(WebSocket, StreamQueue<Map<String, dynamic>>)> connect(
    String token,
  ) async {
    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
    );
    final frames = StreamQueue(
      ws.map((f) => jsonDecode(f as String) as Map<String, dynamic>),
    );
    ws.add(jsonEncode({'type': 'auth', 'token': token}));
    final ready = await frames.next.timeout(const Duration(seconds: 5));
    expect(ready['type'], 'ready');
    return (ws, frames);
  }

  /// The next frame of [type], skipping others (e.g. presence).
  Future<Map<String, dynamic>> nextOf(
    StreamQueue<Map<String, dynamic>> frames,
    String type,
  ) async {
    while (true) {
      final frame = await frames.next.timeout(const Duration(seconds: 5));
      if (frame['type'] == type) return frame;
    }
  }

  Future<Map<String, dynamic>> sendMessage(
    String token,
    String to,
    String body,
  ) async {
    final (status, json, _) = await send(
      'POST',
      '/api/v1/inbox/conversations/$to/messages',
      json: {'body': body},
      token: token,
    );
    expect(status, 201, reason: '$json');
    return json!['data'] as Map<String, dynamic>;
  }

  Future<int> unread(String token) async {
    final (_, json, _) = await send(
      'GET',
      '/api/v1/inbox/unread-count',
      token: token,
    );
    return json!['data']['count'] as int;
  }

  group('/api/v1/inbox', () {
    test('no token 401; users and admins both allowed', () async {
      final (status, _, _) = await send('GET', '/api/v1/inbox/conversations');
      expect(status, 401);

      final (_, userToken) = await createUser('ada@test.io');
      final (userStatus, body, _) = await send(
        'GET',
        '/api/v1/inbox/conversations',
        token: userToken,
      );
      expect(userStatus, 200);
      final contacts = body!['data'] as List;
      expect(contacts.single['contact']['role'], 'admin');
      expect(contacts.single['unreadCount'], 0);
      expect(contacts.single['lastMessage'], isNull);
    });

    test('send, unread badge, history, mark read', () async {
      final (adaId, adaToken) = await createUser('ada@test.io');
      final m1 = await sendMessage(adaToken, 'admin/1', '  Hello boss  ');
      expect(m1['body'], 'Hello boss');
      expect(m1['sender'], {'role': 'user', 'id': adaId});
      expect(m1['recipient'], {'role': 'admin', 'id': 1});
      expect(m1['readAt'], isNull);
      await sendMessage(adaToken, 'admin/1', 'Second');
      await sendMessage(adminToken, 'user/$adaId', 'Hi Ada');

      expect(await unread(adminToken), 2);
      expect(await unread(adaToken), 1);

      var (status, body, _) = await send(
        'GET',
        '/api/v1/inbox/conversations',
        token: adminToken,
      );
      final row = (body!['data'] as List).single as Map;
      expect(row['unreadCount'], 2);
      expect(row['lastMessage']['body'], 'Hi Ada');

      (status, body, _) = await send(
        'GET',
        '/api/v1/inbox/conversations/user/$adaId/messages?limit=2',
        token: adminToken,
      );
      expect(status, 200);
      expect(
        [for (final m in body!['data'] as List) m['body']],
        ['Second', 'Hi Ada'],
      );
      expect(body['meta'], {'hasMore': true});

      (status, body, _) = await send(
        'POST',
        '/api/v1/inbox/conversations/user/$adaId/read',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['messageIds'], hasLength(2));
      expect(await unread(adminToken), 0);
      expect(await unread(adaToken), 1);
    });

    test('validation and workspace scoping', () async {
      final (adaId, adaToken) = await createUser('ada@test.io');
      var (status, body, _) = await send(
        'POST',
        '/api/v1/inbox/conversations/admin/1/messages',
        json: {'body': '   '},
        token: adaToken,
      );
      expect(status, 422);
      expect(body!['error']['details'], contains('body'));

      // Myself, an unknown role, another workspace.
      (status, _, _) = await send(
        'POST',
        '/api/v1/inbox/conversations/user/$adaId/messages',
        json: {'body': 'me'},
        token: adaToken,
      );
      expect(status, 404);
      (status, _, _) = await send(
        'GET',
        '/api/v1/inbox/conversations/robot/1/messages',
        token: adaToken,
      );
      expect(status, 404);

      await send(
        'POST',
        '/api/v1/auth/register',
        json: {
          'name': 'Other',
          'email': 'other@test.io',
          'password': 'other-pass-1',
        },
      );
      final otherToken = await login('other@test.io', 'other-pass-1');
      (status, _, _) = await send(
        'POST',
        '/api/v1/inbox/conversations/user/$adaId/messages',
        json: {'body': 'hi'},
        token: otherToken,
      );
      expect(status, 404);
    });

    test('socket: live messages and seen receipts', () async {
      final (adaId, adaToken) = await createUser('ada@test.io');
      final (adminWs, adminFrames) = await connect(adminToken);
      final (adaWs, adaFrames) = await connect(adaToken);
      addTearDown(() async {
        await adminWs.close();
        await adaWs.close();
      });

      final sent = await sendMessage(adaToken, 'admin/1', 'Ping!');
      final pushed = await nextOf(adminFrames, 'message');
      expect(pushed['type'], 'message');
      expect(pushed['data']['id'], sent['id']);
      // The sender's own tabs hear it too.
      expect((await nextOf(adaFrames, 'message'))['type'], 'message');

      await send(
        'POST',
        '/api/v1/inbox/conversations/user/$adaId/read',
        token: adminToken,
      );
      final receipt = await nextOf(adaFrames, 'read');
      expect(receipt['type'], 'read');
      expect(receipt['data']['reader'], {'role': 'admin', 'id': 1});
      expect(receipt['data']['messageIds'], [sent['id']]);

      adaWs.add(jsonEncode({'type': 'ping'}));
      expect((await nextOf(adaFrames, 'pong'))['type'], 'pong');
    });

    test('presence: online while connected, lastSeenAt when gone', () async {
      final (adaId, adaToken) = await createUser('ada@test.io');
      final (adminWs, adminFrames) = await connect(adminToken);
      addTearDown(adminWs.close);

      final (adaWs, _) = await connect(adaToken);
      final online = await nextOf(adminFrames, 'presence');
      expect(online['data']['account'], {'role': 'user', 'id': adaId});
      expect(online['data']['online'], isTrue);

      // REST shows it too: team list and inbox contacts.
      var (_, users, _) = await send('GET', '/api/v1/users', token: adminToken);
      var ada = (users!['data'] as List).single as Map;
      expect(ada['online'], isTrue);
      expect(ada['isActive'], isTrue);
      expect(ada['lastSeenAt'], isNotNull);
      final (_, inbox, _) = await send(
        'GET',
        '/api/v1/inbox/conversations',
        token: adminToken,
      );
      expect((inbox!['data'] as List).single['contact']['online'], isTrue);

      await adaWs.close();
      final offline = await nextOf(adminFrames, 'presence');
      expect(offline['data']['online'], isFalse);
      expect(offline['data']['lastSeenAt'], isNotNull);

      (_, users, _) = await send('GET', '/api/v1/users', token: adminToken);
      ada = (users!['data'] as List).single as Map;
      expect(ada['online'], isFalse);
      expect(
        DateTime.parse(ada['lastSeenAt'] as String),
        DateTime.parse(offline['data']['lastSeenAt'] as String),
      );
    });

    test('deactivate: socket kicked, tokens dead, login refused', () async {
      final (adaId, adaToken) = await createUser('ada@test.io');
      final (_, loginBody, _) = await send(
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'ada@test.io', 'password': 'user-pass-1'},
      );
      final refreshToken = loginBody!['data']['refreshToken'] as String;
      final (adaWs, adaFrames) = await connect(adaToken);

      var (status, body, _) = await send(
        'PATCH',
        '/api/v1/users/$adaId',
        json: {'isActive': false},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['isActive'], isFalse);

      expect((await nextOf(adaFrames, 'deactivated'))['type'], 'deactivated');
      await adaFrames.rest.drain<void>().timeout(const Duration(seconds: 5));
      expect(adaWs.closeCode, 4403);

      // The still-unexpired access token no longer works…
      (status, _, _) = await send('GET', '/api/v1/auth/me', token: adaToken);
      expect(status, 401);
      // …nor the refresh token, nor a new login, nor a new socket.
      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': refreshToken},
      );
      expect(status, 401);
      (status, body, _) = await send(
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'ada@test.io', 'password': 'user-pass-1'},
      );
      expect(status, 403);
      expect(body!['error']['message'], contains('deactivated'));
      final ws = await WebSocket.connect(
        'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
      );
      ws.add(jsonEncode({'type': 'auth', 'token': adaToken}));
      await ws.drain<void>().timeout(const Duration(seconds: 5));
      expect(ws.closeCode, 4403);

      // Can't be messaged; shows as inactive in the inbox.
      (status, _, _) = await send(
        'POST',
        '/api/v1/inbox/conversations/user/$adaId/messages',
        json: {'body': 'hello?'},
        token: adminToken,
      );
      expect(status, 409);

      // Reactivated: can sign in again.
      (status, _, _) = await send(
        'PATCH',
        '/api/v1/users/$adaId',
        json: {'isActive': true},
        token: adminToken,
      );
      expect(status, 200);
      expect(await login('ada@test.io', 'user-pass-1'), isNotEmpty);
    });

    test('socket: a bad token is closed with 4401', () async {
      final ws = await WebSocket.connect(
        'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
      );
      ws.add(jsonEncode({'type': 'auth', 'token': 'nope'}));
      await ws.drain<void>().timeout(const Duration(seconds: 5));
      expect(ws.closeCode, 4401);
    });
  });
}
