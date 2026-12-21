import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
/// Departments CRUD against the real test DB (`make db-up`).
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
      'TRUNCATE refresh_tokens, users, departments, admins '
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

  group('/api/v1/departments', () {
    test('users get 403; no token 401', () async {
      final (_, userToken) = await createUser('ada@test.io');
      var (status, _, _) = await send(
        'GET',
        '/api/v1/departments',
        token: userToken,
      );
      expect(status, 403);
      (status, _, _) = await send('GET', '/api/v1/departments');
      expect(status, 401);
    });

    test('full CRUD as admin, with userCount', () async {
      var (status, body, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': ' Engineering ', 'description': 'Builds things'},
        token: adminToken,
      );
      expect(status, 201);
      expect(body!['data'], containsPair('name', 'Engineering'));
      expect(body['data'], containsPair('userCount', 0));
      final id = body['data']['id'] as int;

      (status, _, _) = await send(
        'POST',
        '/api/v1/users',
        json: {
          'name': 'Ada',
          'email': 'ada@test.io',
          'password': 'pass-1234',
          'departmentId': id,
        },
        token: adminToken,
      );
      expect(status, 201);

      (status, body, _) = await send(
        'GET',
        '/api/v1/departments',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data'], hasLength(1));
      expect(body['data'][0]['userCount'], 1);

      (status, body, _) = await send(
        'PATCH',
        '/api/v1/departments/$id',
        json: {'name': 'R&D', 'description': null},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['name'], 'R&D');
      expect(body['data']['description'], isNull);

      (status, _, _) = await send(
        'DELETE',
        '/api/v1/departments/$id',
        token: adminToken,
      );
      expect(status, 204);

      // Its user is kept, without a department.
      (status, body, _) = await send('GET', '/api/v1/users', token: adminToken);
      expect(body!['data'][0]['departmentId'], isNull);

      (status, _, _) = await send(
        'GET',
        '/api/v1/departments/$id',
        token: adminToken,
      );
      expect(status, 404);
    });

    test('duplicate name → 409; validation → 422', () async {
      var (status, _, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': 'Ops'},
        token: adminToken,
      );
      expect(status, 201);
      (status, _, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': 'Ops'},
        token: adminToken,
      );
      expect(status, 409);
      final (s422, body, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': ''},
        token: adminToken,
      );
      expect(s422, 422);
      expect(body!['error']['details'], contains('name'));
    });

    test('another admin cannot see or change my departments', () async {
      final (_, created, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': 'Mine'},
        token: adminToken,
      );
      final id = created!['data']['id'];
      final (_, reg, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {'name': 'B', 'email': 'b@test.io', 'password': 'pass-1234'},
      );
      final other = reg!['data']['accessToken'] as String;

      var (status, body, _) = await send(
        'GET',
        '/api/v1/departments',
        token: other,
      );
      expect(body!['data'], isEmpty);
      for (final method in ['GET', 'PATCH', 'DELETE']) {
        (status, _, _) = await send(
          method,
          '/api/v1/departments/$id',
          json: method == 'PATCH' ? {'name': 'X'} : null,
          token: other,
        );
        expect(status, 404, reason: method);
      }
    });
  });
}
