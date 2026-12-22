import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
/// Projects CRUD against the real test DB (`make db-up`).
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
      'TRUNCATE refresh_tokens, projects, users, departments, admins '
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

  Future<int> createDepartment(String name, {String? token}) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/departments',
      json: {'name': name},
      token: token ?? adminToken,
    );
    expect(status, 201);
    return body!['data']['id'] as int;
  }

  Future<Map<String, dynamic>> createProject(Map<String, Object?> json) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/projects',
      json: json,
      token: adminToken,
    );
    expect(status, 201, reason: '$body');
    return body!['data'] as Map<String, dynamic>;
  }

  group('/api/v1/projects', () {
    test('a user without permissions: own list only, no writes', () async {
      await createProject({'name': 'Hidden'});
      final (_, userToken) = await createUser('ada@test.io');
      var (status, body, _) = await send(
        'GET',
        '/api/v1/projects',
        token: userToken,
      );
      expect(status, 200);
      expect(body!['data'], isEmpty);
      (status, body, _) = await send(
        'POST',
        '/api/v1/projects',
        json: {'name': 'X'},
        token: userToken,
      );
      expect(status, 403);
      expect(body!['error']['message'], 'Requires one of: projects.create');
      (status, _, _) = await send('GET', '/api/v1/projects');
      expect(status, 401);
    });

    test('create with defaults, department and lead embedded', () async {
      final dept = await createDepartment('Engineering');
      final (lead, _) = await createUser('ada@test.io');
      final p = await createProject({
        'name': '  Apollo ',
        'startDate': '2026-01-10',
        'dueDate': '2026-02-01',
        'departmentId': dept,
        'leadId': lead,
      });
      expect(p['name'], 'Apollo');
      expect(p['status'], 'planning');
      expect(p['priority'], 'medium');
      expect(p['startDate'], '2026-01-10');
      expect(p['dueDate'], '2026-02-01');
      expect(p['department'], {'id': dept, 'name': 'Engineering'});
      expect(p['lead'], {'id': lead, 'name': 'Ada', 'email': 'ada@test.io'});

      final (status, body, _) = await send(
        'GET',
        '/api/v1/projects/${p['id']}',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data'], p);
    });

    test('validation: 422 for bad fields, dates, refs', () async {
      for (final json in <Map<String, Object?>>[
        {'name': ''},
        {'name': 'A', 'status': 'done'},
        {'name': 'A', 'startDate': '2026-02-30'},
        {'name': 'A', 'startDate': '2026-03-02', 'dueDate': '2026-03-01'},
        {'name': 'A', 'departmentId': 999},
        {'name': 'A', 'leadId': 999},
      ]) {
        final (status, _, _) = await send(
          'POST',
          '/api/v1/projects',
          json: json,
          token: adminToken,
        );
        expect(status, 422, reason: '$json');
      }
    });

    test('list: paginated, filtered, case-insensitive search', () async {
      final dept = await createDepartment('Eng');
      await createProject({'name': 'Apollo', 'priority': 'high'});
      await createProject({
        'name': 'Gemini',
        'status': 'active',
        'departmentId': dept,
      });
      await createProject({'name': 'Mercury 100%'});

      var (status, body, _) = await send(
        'GET',
        '/api/v1/projects?pageSize=2',
        token: adminToken,
      );
      expect(status, 200);
      expect((body!['data'] as List).map((p) => p['name']), [
        'Mercury 100%',
        'Gemini',
      ]);
      expect(body['meta'], {
        'page': 1,
        'pageSize': 2,
        'total': 3,
        'totalPages': 2,
      });

      Future<List<Object?>> names(String query) async {
        final (status, body, _) = await send(
          'GET',
          '/api/v1/projects?$query',
          token: adminToken,
        );
        expect(status, 200, reason: query);
        return (body!['data'] as List).map((p) => p['name']).toList();
      }

      expect(await names('status=active'), ['Gemini']);
      expect(await names('priority=high'), ['Apollo']);
      expect(await names('departmentId=$dept'), ['Gemini']);
      expect(await names('search=APOL'), ['Apollo']);
      expect(await names('search=%25'), ['Mercury 100%']); // literal %
      expect(await names('search=zzz'), isEmpty);

      (status, _, _) = await send(
        'GET',
        '/api/v1/projects?status=nope',
        token: adminToken,
      );
      expect(status, 422);
    });

    test('patch: null clears, absent keeps; delete', () async {
      final dept = await createDepartment('Eng');
      final p = await createProject({
        'name': 'Apollo',
        'description': 'Moon',
        'departmentId': dept,
      });
      final path = '/api/v1/projects/${p['id']}';

      var (status, body, _) = await send(
        'PATCH',
        path,
        json: {'status': 'onHold', 'departmentId': null},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['status'], 'onHold');
      expect(body['data']['department'], isNull);
      expect(body['data']['description'], 'Moon');
      expect(body['data']['updatedAt'], isNotNull);

      (status, _, _) = await send('PATCH', path, json: {}, token: adminToken);
      expect(status, 422);

      (status, _, _) = await send('DELETE', path, token: adminToken);
      expect(status, 204);
      (status, _, _) = await send('GET', path, token: adminToken);
      expect(status, 404);
    });

    test('deleting the department or lead keeps the project', () async {
      final dept = await createDepartment('Eng');
      final (lead, _) = await createUser('ada@test.io');
      final p = await createProject({
        'name': 'Apollo',
        'departmentId': dept,
        'leadId': lead,
      });
      await send('DELETE', '/api/v1/departments/$dept', token: adminToken);
      await send('DELETE', '/api/v1/users/$lead', token: adminToken);

      final (status, body, _) = await send(
        'GET',
        '/api/v1/projects/${p['id']}',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['department'], isNull);
      expect(body['data']['lead'], isNull);
    });

    test('another admin\'s projects are invisible (404)', () async {
      final p = await createProject({'name': 'Mine'});
      final (status, _, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {
          'name': 'Other',
          'email': 'other@test.io',
          'password': 'other-pass-1',
        },
      );
      expect(status, 200);
      final otherToken = await login('other@test.io', 'other-pass-1');

      final (s1, _, _) = await send(
        'GET',
        '/api/v1/projects/${p['id']}',
        token: otherToken,
      );
      expect(s1, 404);
      final (_, list, _) = await send(
        'GET',
        '/api/v1/projects',
        token: otherToken,
      );
      expect(list!['data'], isEmpty);
    });
  });
}
