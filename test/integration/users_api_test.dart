import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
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

  /// Admin creates a normal user and returns (id, token).
  Future<(int, String)> createUser(String email) async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': email, 'password': 'user-pass-1'},
      token: adminToken,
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
    await database.session.run('TRUNCATE users RESTART IDENTITY');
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

  group('auth', () {
    test('login returns a bearer token and the user (no password)', () async {
      final (status, body, _) = await send(
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'ADMIN@test.io', 'password': 'admin-pass-1'},
      );
      expect(status, 200);
      final data = body!['data'] as Map<String, dynamic>;
      expect(data['tokenType'], 'Bearer');
      expect(data['expiresIn'], 3600);
      expect(data['user']['role'], 'admin');
      expect(jsonEncode(body), isNot(contains('password')));
    });

    test('wrong password and unknown email both return 401', () async {
      for (final creds in [
        {'email': 'admin@test.io', 'password': 'nope'},
        {'email': 'ghost@test.io', 'password': 'admin-pass-1'},
      ]) {
        final (status, body, _) = await send(
          'POST',
          '/api/v1/auth/login',
          json: creds,
        );
        expect(status, 401);
        expect(body!['error']['message'], 'Invalid email or password');
      }
    });

    test('GET /auth/me returns the caller', () async {
      final (status, body, _) = await send(
        'GET',
        '/api/v1/auth/me',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['email'], 'admin@test.io');

      final (noToken, _, _) = await send('GET', '/api/v1/auth/me');
      expect(noToken, 401);
    });

    test('register: admin → 201, user → 403, anonymous → 401', () async {
      final payload = {
        'name': 'Grace',
        'email': 'grace@test.io',
        'password': 'grace-pass-1',
        'role': 'admin',
      };
      var (status, body, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: payload,
        token: adminToken,
      );
      expect(status, 201);
      expect(body!['data']['role'], 'admin');
      expect(await login('grace@test.io', 'grace-pass-1'), isNotEmpty);

      final (_, userToken) = await createUser('ada@test.io');
      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {...payload, 'email': 'x@test.io'},
        token: userToken,
      );
      expect(status, 403);

      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {...payload, 'email': 'y@test.io'},
      );
      expect(status, 401);
    });
  });

  group('/api/v1/users', () {
    test('needs a token, even to read', () async {
      final (status, _, _) = await send('GET', '/api/v1/users');
      expect(status, 401);
    });

    test('a normal user can read but not write', () async {
      final (id, userToken) = await createUser('ada@test.io');
      var (status, body, _) = await send(
        'GET',
        '/api/v1/users',
        token: userToken,
      );
      expect(status, 200);
      expect(body!['data'], hasLength(2));

      (status, body, _) = await send(
        'PATCH',
        '/api/v1/users/$id',
        json: {'role': 'admin'},
        token: userToken,
      );
      expect(status, 403);
      expect(body!['error']['message'], 'Requires the admin role');
    });

    test('full CRUD as admin', () async {
      var (status, body, _) = await send(
        'POST',
        '/api/v1/users',
        json: {'name': 'Ada', 'email': 'ada@test.io', 'password': 'pass-1234'},
        token: adminToken,
      );
      expect(status, 201);
      expect(body!['data']['role'], 'user');
      expect(jsonEncode(body), isNot(contains('password')));
      final id = body['data']['id'];

      (status, body, _) = await send(
        'PATCH',
        '/api/v1/users/$id',
        json: {'name': 'Grace', 'password': 'new-pass-99'},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['name'], 'Grace');
      expect(await login('ada@test.io', 'new-pass-99'), isNotEmpty);

      (status, body, _) = await send(
        'DELETE',
        '/api/v1/users/$id',
        token: adminToken,
      );
      expect(status, 204);

      (status, body, _) = await send(
        'GET',
        '/api/v1/users/$id',
        token: adminToken,
      );
      expect(status, 404);
    });

    test('the last admin cannot be deleted or demoted (409)', () async {
      var (status, body, _) = await send(
        'DELETE',
        '/api/v1/users/1',
        token: adminToken,
      );
      expect(status, 409);
      expect(body!['error']['message'], 'Cannot remove the last admin');

      (status, _, _) = await send(
        'PATCH',
        '/api/v1/users/1',
        json: {'role': 'user'},
        token: adminToken,
      );
      expect(status, 409);
    });

    test('duplicate email returns 409', () async {
      final (status, _, _) = await send(
        'POST',
        '/api/v1/users',
        json: {
          'name': 'Copy',
          'email': 'admin@test.io',
          'password': 'pass-1234',
        },
        token: adminToken,
      );
      expect(status, 409);
    });

    test('validation errors return 422 with details', () async {
      final (status, body, _) = await send(
        'POST',
        '/api/v1/users',
        json: {'name': '', 'email': 'bad', 'password': 'short', 'role': 'root'},
        token: adminToken,
      );
      expect(status, 422);
      expect(
        (body!['error']['details'] as Map).keys,
        containsAll(['name', 'email', 'password', 'role']),
      );
    });

    test('invalid JSON returns 400', () async {
      final req = await client.postUrl(base.resolve('/api/v1/users'));
      req.headers.set('authorization', 'Bearer $adminToken');
      req.write('{oops');
      final res = await req.close();
      await res.drain<void>();
      expect(res.statusCode, 400);
    });

    test('non-numeric id returns 400', () async {
      final (status, _, _) = await send(
        'GET',
        '/api/v1/users/abc',
        token: adminToken,
      );
      expect(status, 400);
    });
  });

  group('app', () {
    test('GET /health is public and reports the database', () async {
      final (status, body, headers) = await send('GET', '/health');
      expect(status, 200);
      expect(body!['database'], 'up');
      expect(headers.value('x-request-id'), isNotNull);
    });

    test('unknown route returns JSON 404', () async {
      final (status, body, _) = await send('GET', '/nope');
      expect(status, 404);
      expect(body!['error']['status'], 404);
    });

    test('CORS preflight allows the authorization header', () async {
      final (status, _, headers) = await send('OPTIONS', '/api/v1/users');
      expect(status, 204);
      expect(
        headers.value('access-control-allow-headers'),
        contains('authorization'),
      );
    });
  });
}
