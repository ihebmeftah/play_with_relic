import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
/// Tasks CRUD + board filters against the real test DB (`make db-up`).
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
      'TRUNCATE refresh_tokens, tasks, projects, users, departments, admins '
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

  Future<int> createProject(String name, {String? token}) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/projects',
      json: {'name': name},
      token: token ?? adminToken,
    );
    expect(status, 201, reason: '$body');
    return body!['data']['id'] as int;
  }

  Future<Map<String, dynamic>> createTask(
    Map<String, Object?> json, {
    String? token,
  }) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/tasks',
      json: json,
      token: token ?? adminToken,
    );
    expect(status, 201, reason: '$body');
    return body!['data'] as Map<String, dynamic>;
  }

  Future<List<String>> titles(String query) async {
    final (status, body, _) = await send(
      'GET',
      '/api/v1/tasks$query',
      token: adminToken,
    );
    expect(status, 200, reason: '$body');
    return [
      for (final t in body!['data'] as List) (t as Map)['title'] as String,
    ];
  }

  group('/api/v1/tasks', () {
    test('a user without permissions: own list only, no writes', () async {
      await createTask({'title': 'Not mine'});
      final (_, userToken) = await createUser('ada@test.io');
      var (status, body, _) = await send(
        'GET',
        '/api/v1/tasks',
        token: userToken,
      );
      expect(status, 200);
      expect(body!['data'], isEmpty);
      (status, _, _) = await send(
        'POST',
        '/api/v1/tasks',
        json: {'title': 'X'},
        token: userToken,
      );
      expect(status, 403);
      (status, _, _) = await send('GET', '/api/v1/tasks');
      expect(status, 401);
    });

    test('create standalone with defaults', () async {
      final t = await createTask({'title': '  Write docs  '});
      expect(t['title'], 'Write docs');
      expect(t['status'], 'todo');
      expect(t['priority'], 'medium');
      expect(t['project'], isNull);
      expect(t['assignee'], isNull);
      expect(t['dueDate'], isNull);
    });

    test('create in a project with assignee; embedded in responses', () async {
      final project = await createProject('Apollo');
      final (userId, _) = await createUser('ada@test.io');
      final t = await createTask({
        'title': 'Design',
        'priority': 'high',
        'dueDate': '2026-03-31',
        'projectId': project,
        'assigneeId': userId,
      });
      expect(t['project'], {'id': project, 'name': 'Apollo'});
      expect(t['assignee']['id'], userId);
      expect(t['dueDate'], '2026-03-31');

      final (status, body, _) = await send(
        'GET',
        '/api/v1/tasks/${t['id']}',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['project']['name'], 'Apollo');
    });

    test('validation: blank title, bad enum/date, foreign refs', () async {
      final (_, body, _) = await send(
        'POST',
        '/api/v1/tasks',
        json: {'title': ' ', 'status': 'later', 'dueDate': '2026-02-30'},
        token: adminToken,
      );
      expect(
        (body!['error']['details'] as Map).keys,
        containsAll(['title', 'status', 'dueDate']),
      );

      // Another admin's project.
      await send(
        'POST',
        '/api/v1/auth/register',
        json: {
          'name': 'Bob',
          'email': 'bob@test.io',
          'password': 'other-pass-1',
        },
      );
      final bobToken = await login('bob@test.io', 'other-pass-1');
      final bobProject = await createProject('Bob\'s', token: bobToken);
      final (status, err, _) = await send(
        'POST',
        '/api/v1/tasks',
        json: {'title': 'x', 'projectId': bobProject},
        token: adminToken,
      );
      expect(status, 422);
      expect(err!['error']['details'], contains('projectId'));

      // Filtering by it is 404.
      final (listStatus, _, _) = await send(
        'GET',
        '/api/v1/tasks?projectId=$bobProject',
        token: adminToken,
      );
      expect(listStatus, 404);
    });

    test('list filters and board order', () async {
      final project = await createProject('Apollo');
      await createTask({
        'title': 'Low',
        'priority': 'low',
        'projectId': project,
      });
      await createTask({
        'title': 'Urgent',
        'priority': 'urgent',
        'projectId': project,
      });
      await createTask({'title': 'Solo', 'status': 'done'});

      expect(await titles(''), ['Urgent', 'Solo', 'Low']);
      expect(await titles('?projectId=$project'), ['Urgent', 'Low']);
      expect(await titles('?withoutProject=true'), ['Solo']);
      expect(await titles('?status=done'), ['Solo']);
      expect(await titles('?search=URG'), ['Urgent']);

      final (status, _, _) = await send(
        'GET',
        '/api/v1/tasks?withoutProject=maybe',
        token: adminToken,
      );
      expect(status, 422);
    });

    test('PATCH status (board move), clear project, delete', () async {
      final project = await createProject('Apollo');
      final t = await createTask({'title': 'Card', 'projectId': project});
      final path = '/api/v1/tasks/${t['id']}';

      var (status, body, _) = await send(
        'PATCH',
        path,
        json: {'status': 'inReview'},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['status'], 'inReview');
      expect(body['data']['project']['id'], project);

      (status, body, _) = await send(
        'PATCH',
        path,
        json: {'projectId': null},
        token: adminToken,
      );
      expect(body!['data']['project'], isNull);
      expect(body['data']['status'], 'inReview');

      (status, _, _) = await send('DELETE', path, token: adminToken);
      expect(status, 204);
      (status, _, _) = await send('GET', path, token: adminToken);
      expect(status, 404);
    });

    test('deleting a project deletes its tasks', () async {
      final project = await createProject('Apollo');
      await createTask({'title': 'In project', 'projectId': project});
      await createTask({'title': 'Solo'});
      final (status, _, _) = await send(
        'DELETE',
        '/api/v1/projects/$project',
        token: adminToken,
      );
      expect(status, 204);
      expect(await titles(''), ['Solo']);
    });
  });
}
