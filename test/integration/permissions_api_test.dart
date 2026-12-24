import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// User permissions (`users.permissions`) against the real test DB.
void main() {
  const config = AppConfig(
    logRequests: false,
    auth: AuthConfig(
      bcryptCost: 4,
      adminEmail: 'admin@test.io',
      adminPassword: 'admin-pass-1',
    ),
  );

  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  late String admin;
  final client = HttpClient();

  Future<(int, Map<String, dynamic>?)> send(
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
    );
  }

  Future<String> login(String email, String password) async {
    final (status, body) = await send(
      'POST',
      '/api/v1/auth/login',
      json: {'email': email, 'password': password},
    );
    expect(status, 200, reason: 'login as $email');
    return body!['data']['accessToken'] as String;
  }

  /// Creates a user (by the admin) with [permissions]: (id, token).
  Future<(int, String)> user(String email, [List<String>? permissions]) async {
    final (status, body) = await send(
      'POST',
      '/api/v1/users',
      json: {
        'name': email.split('@').first,
        'email': email,
        'password': 'user-pass-1',
        'permissions': ?permissions,
      },
      token: admin,
    );
    expect(status, 201, reason: '$body');
    return (body!['data']['id'] as int, await login(email, 'user-pass-1'));
  }

  Future<int> create(
    String path,
    Map<String, Object?> json,
    String token,
  ) async {
    final (status, body) = await send('POST', path, json: json, token: token);
    expect(status, 201, reason: '$path $body');
    return body!['data']['id'] as int;
  }

  List<int> ids(Map<String, dynamic>? body) => [
    for (final item in body!['data'] as List) item['id'] as int,
  ];

  setUpAll(() async {
    final dbConfig = AppConfig.load().database.forTests();
    database = openDatabase(dbConfig);
    if (!await database.ping()) {
      fail('PostgreSQL test DB unreachable. Run `make db-up` first.');
    }
    await migrateDatabase(database);
  });

  setUp(() async {
    await database.session.run(
      'TRUNCATE refresh_tokens, sessions, users, admins '
      'RESTART IDENTITY CASCADE',
    );
    await bootstrapAdmin(config, database);
    app = buildApp(config, database: database);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
    admin = await login('admin@test.io', 'admin-pass-1');
  });

  tearDown(() => app.close());
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  test('defaults, /auth/me, admin edits, unknown keys', () async {
    final (id, token) = await user('ada@test.io');
    var (_, body) = await send('GET', '/api/v1/auth/me', token: token);
    expect(body!['data']['permissions'], ['inbox']);
    (_, body) = await send('GET', '/api/v1/auth/me', token: admin);
    expect(body!['data']['permissions'], hasLength(14)); // admin: all

    int status;
    (status, body) = await send(
      'PATCH',
      '/api/v1/users/$id',
      json: {
        'permissions': ['tasks.create', 'projects.viewAll', 'tasks.create'],
      },
      token: admin,
    );
    expect(status, 200);
    expect(body!['data']['permissions'], ['projects.viewAll', 'tasks.create']);
    (_, body) = await send('GET', '/api/v1/auth/me', token: token);
    expect(body!['data']['permissions'], ['projects.viewAll', 'tasks.create']);

    (status, body) = await send(
      'PATCH',
      '/api/v1/users/$id',
      json: {
        'permissions': ['projects.fly'],
      },
      token: admin,
    );
    expect(status, 422);
  });

  test('projects: own vs viewAll, writes need projects.*', () async {
    final (ada, adaToken) = await user('ada@test.io', ['projects.create']);
    final (_, bobToken) = await user('bob@test.io', ['projects.viewAll']);
    final led = await create('/api/v1/projects', {
      'name': 'Led by Ada',
      'leadId': ada,
    }, admin);
    final withTask = await create('/api/v1/projects', {'name': 'Task'}, admin);
    await create('/api/v1/tasks', {
      'title': 'For Ada',
      'projectId': withTask,
      'assigneeId': ada,
    }, admin);
    final other = await create('/api/v1/projects', {'name': 'Other'}, admin);

    var (_, body) = await send('GET', '/api/v1/projects', token: adaToken);
    expect(ids(body)..sort(), [led, withTask]);
    expect(
      (await send('GET', '/api/v1/projects/$other', token: adaToken)).$1,
      404,
    );
    (_, body) = await send('GET', '/api/v1/projects', token: bobToken);
    expect(ids(body)..sort(), [led, withTask, other]);

    // Ada may create; without a lead she becomes it (so she still sees it).
    final mine = await create('/api/v1/projects', {'name': 'Mine'}, adaToken);
    (_, body) = await send('GET', '/api/v1/projects/$mine', token: adaToken);
    expect(body!['data']['lead']['id'], ada);
    // …but not update or delete.
    expect(
      (await send(
        'PATCH',
        '/api/v1/projects/$mine',
        json: {'name': 'X'},
        token: adaToken,
      )).$1,
      403,
    );
    expect(
      (await send('DELETE', '/api/v1/projects/$mine', token: bobToken)).$1,
      403,
    );
  });

  test(
    'tasks: own = assigned; update/delete limited to what you see',
    () async {
      final (ada, adaToken) = await user('ada@test.io', [
        'tasks.update',
        'tasks.delete',
      ]);
      final mine = await create('/api/v1/tasks', {
        'title': 'Mine',
        'assigneeId': ada,
      }, admin);
      final theirs = await create('/api/v1/tasks', {'title': 'Theirs'}, admin);

      var (_, body) = await send('GET', '/api/v1/tasks', token: adaToken);
      expect(ids(body), [mine]);
      var (status, _) = await send(
        'PATCH',
        '/api/v1/tasks/$theirs',
        json: {'status': 'done'},
        token: adaToken,
      );
      expect(status, 404);
      (status, _) = await send(
        'PATCH',
        '/api/v1/tasks/$mine',
        json: {'status': 'done'},
        token: adaToken,
      );
      expect(status, 200);
      (status, _) = await send(
        'DELETE',
        '/api/v1/tasks/$mine',
        token: adaToken,
      );
      expect(status, 204);
      (status, _) = await send(
        'POST',
        '/api/v1/tasks',
        json: {'title': 'New'},
        token: adaToken,
      );
      expect(status, 403);
    },
  );

  test('users: managers act for the admin, but never on permissions or '
      'themselves', () async {
    final (manager, token) = await user('max@test.io', [
      'users.view',
      'users.create',
      'users.update',
      'users.delete',
    ]);
    var (status, body) = await send('GET', '/api/v1/users', token: token);
    expect(status, 200);
    expect(body!['meta']['total'], 1);

    (status, body) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Eve', 'email': 'eve@test.io', 'password': 'user-pass-1'},
      token: token,
    );
    expect(status, 201);
    final eve = body!['data']['id'] as int;
    expect(body['data']['adminId'], 1); // the manager's admin
    expect(body['data']['permissions'], ['inbox']);

    (status, body) = await send(
      'PATCH',
      '/api/v1/users/$eve',
      json: {'isActive': false},
      token: token,
    );
    expect(status, 200);

    for (final (method, path, json) in [
      (
        'POST',
        '/api/v1/users',
        {
          'name': 'X',
          'email': 'x@test.io',
          'password': 'user-pass-1',
          'permissions': ['users.create'],
        },
      ),
      (
        'PATCH',
        '/api/v1/users/$eve',
        {
          'permissions': ['users.view'],
        },
      ),
      ('PATCH', '/api/v1/users/$manager', {'name': 'Me'}),
      ('DELETE', '/api/v1/users/$manager', null),
    ]) {
      (status, _) = await send(method, path, json: json, token: token);
      expect(status, 403, reason: '$method $path $json');
    }
    // Departments: readable by user managers, never writable.
    expect((await send('GET', '/api/v1/departments', token: token)).$1, 200);
    expect(
      (await send(
        'POST',
        '/api/v1/departments',
        json: {'name': 'Ops'},
        token: token,
      )).$1,
      403,
    );
  });

  test('inbox off: no inbox for them, nobody can message them; live '
      'account event', () async {
    final (ada, adaToken) = await user('ada@test.io');
    final (bob, bobToken) = await user('bob@test.io');

    // Bob's app is open: the admin's change reaches it.
    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
    );
    final frames = StreamQueue(
      ws.map((f) => jsonDecode(f as String) as Map<String, dynamic>),
    );
    ws.add(jsonEncode({'type': 'auth', 'token': bobToken}));
    expect((await frames.next)['type'], 'ready');

    var (status, _) = await send(
      'PATCH',
      '/api/v1/users/$bob',
      json: {'permissions': <String>[]},
      token: admin,
    );
    expect(status, 200);
    while ((await frames.next.timeout(const Duration(seconds: 5)))['type'] !=
        'account') {}

    (status, _) = await send(
      'GET',
      '/api/v1/inbox/conversations',
      token: bobToken,
    );
    expect(status, 403);
    final (_, body) = await send(
      'GET',
      '/api/v1/inbox/conversations',
      token: adaToken,
    );
    final contacts = [
      for (final c in body!['data'] as List) c['contact']['email'],
    ];
    // Still listed, with presence: only messaging is off.
    expect(contacts, unorderedEquals(['admin@test.io', 'bob@test.io']));
    final bobRow = (body['data'] as List)
        .map((c) => c['contact'] as Map<String, dynamic>)
        .firstWhere((c) => c['email'] == 'bob@test.io');
    expect(bobRow['canMessage'], isFalse);
    expect(bobRow['online'], isTrue);
    expect(bobRow['lastSeenAt'], isNotNull);
    (status, _) = await send(
      'POST',
      '/api/v1/inbox/conversations/user/$bob/messages',
      json: {'body': 'hi'},
      token: adaToken,
    );
    expect(status, 409);
    expect(ada, isNot(bob));
    await ws.close();
  });
}
