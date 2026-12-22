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

    test('GET /auth/me returns the caller, admin or user', () async {
      var (status, body, _) = await send(
        'GET',
        '/api/v1/auth/me',
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['email'], 'admin@test.io');
      expect(body['data']['role'], 'admin');

      // Same id 1 as the admin: the role claim picks the users table.
      final (_, userToken) = await createUser('ada@test.io');
      (status, body, _) = await send(
        'GET',
        '/api/v1/auth/me',
        token: userToken,
      );
      expect(status, 200);
      expect(body!['data'], containsPair('email', 'ada@test.io'));
      expect(body['data'], containsPair('role', 'user'));
      expect(body['data'], containsPair('adminId', 1));

      final (noToken, _, _) = await send('GET', '/api/v1/auth/me');
      expect(noToken, 401);
    });

    test('register: public, creates an admin and returns a token', () async {
      final payload = {
        'name': 'Grace',
        'email': 'grace@test.io',
        'password': 'grace-pass-1',
      };
      var (status, body, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: payload,
      );
      expect(status, 200);
      final data = body!['data'] as Map<String, dynamic>;
      expect(data['accessToken'], isNotEmpty);
      expect(data['tokenType'], 'Bearer');
      expect(data['user']['role'], 'admin');
      expect(await login('grace@test.io', 'grace-pass-1'), isNotEmpty);

      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: payload,
      );
      expect(status, 409);
    });

    test('refresh rotates the token pair; logout revokes it', () async {
      final (_, login, _) = await send(
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'admin@test.io', 'password': 'admin-pass-1'},
      );
      final first = login!['data']['refreshToken'] as String;
      expect(login['data']['refreshExpiresIn'], 30 * 24 * 3600);

      var (status, body, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': first},
      );
      expect(status, 200);
      final data = body!['data'] as Map<String, dynamic>;
      expect(data['user']['role'], 'admin');
      final second = data['refreshToken'] as String;
      expect(second, isNot(first));

      // The new access token works.
      (status, _, _) = await send(
        'GET',
        '/api/v1/auth/me',
        token: data['accessToken'] as String,
      );
      expect(status, 200);

      // The old refresh token is single-use.
      (status, body, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': first},
      );
      expect(status, 401);
      expect(body!['error']['message'], 'Invalid refresh token');

      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/logout',
        json: {'refreshToken': second},
      );
      expect(status, 204);
      (status, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': second},
      );
      expect(status, 401);
    });

    test('refresh validates its body', () async {
      final (status, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: <String, Object?>{},
      );
      expect(status, 422);
    });

    test('register refuses an email that belongs to a user', () async {
      await createUser('ada@test.io');
      final (status, _, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {'name': 'A', 'email': 'ada@test.io', 'password': 'pass-1234'},
      );
      expect(status, 409);
    });
  });

  group('/api/v1/users', () {
    test('needs a token, even to read', () async {
      final (status, _, _) = await send('GET', '/api/v1/users');
      expect(status, 401);
    });

    test('users without users.* permissions get 403 on /users', () async {
      final (id, userToken) = await createUser('ada@test.io');
      for (final (method, path) in [
        ('GET', '/api/v1/users'),
        ('GET', '/api/v1/users/$id'),
        ('PATCH', '/api/v1/users/$id'),
        ('DELETE', '/api/v1/users/$id'),
      ]) {
        final (status, body, _) = await send(
          method,
          path,
          json: method == 'PATCH' ? {'name': 'X'} : null,
          token: userToken,
        );
        expect(status, 403, reason: '$method $path');
        expect(body!['error']['message'], startsWith('Requires one of: '));
      }
    });

    test('each admin sees and manages only their own users', () async {
      final (mine, _) = await createUser('ada@test.io');
      final (status0, reg, _) = await send(
        'POST',
        '/api/v1/auth/register',
        json: {'name': 'B', 'email': 'b@test.io', 'password': 'pass-1234'},
      );
      expect(status0, 200);
      final otherToken = reg!['data']['accessToken'] as String;
      final (theirs, _) = await createUser('grace@test.io', token: otherToken);

      var (status, body, _) = await send(
        'GET',
        '/api/v1/users',
        token: adminToken,
      );
      expect(status, 200);
      expect((body!['data'] as List).map((u) => u['id']), [mine]);

      (status, body, _) = await send('GET', '/api/v1/users', token: otherToken);
      expect((body!['data'] as List).map((u) => u['id']), [theirs]);

      for (final method in ['GET', 'PATCH', 'DELETE']) {
        (status, _, _) = await send(
          method,
          '/api/v1/users/$theirs',
          json: method == 'PATCH' ? {'name': 'X'} : null,
          token: adminToken,
        );
        expect(status, 404, reason: '$method another admin\'s user');
      }
    });

    test('full CRUD as admin', () async {
      var (status, body, _) = await send(
        'POST',
        '/api/v1/users',
        json: {'name': 'Ada', 'email': 'ada@test.io', 'password': 'pass-1234'},
        token: adminToken,
      );
      expect(status, 201);
      expect(body!['data']['adminId'], 1);
      expect(body['data'], isNot(contains('role')));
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

    test('GET /users is paginated with meta', () async {
      for (var i = 1; i <= 5; i++) {
        await createUser('u$i@test.io');
      }
      var (status, body, _) = await send(
        'GET',
        '/api/v1/users?page=2&pageSize=2',
        token: adminToken,
      );
      expect(status, 200);
      expect((body!['data'] as List).map((u) => u['email']), [
        'u3@test.io',
        'u4@test.io',
      ]);
      expect(body['meta'], {
        'page': 2,
        'pageSize': 2,
        'total': 5,
        'totalPages': 3,
      });

      (status, body, _) = await send('GET', '/api/v1/users', token: adminToken);
      expect(body!['meta'], containsPair('pageSize', 20));

      (status, body, _) = await send(
        'GET',
        '/api/v1/users?page=0&pageSize=500',
        token: adminToken,
      );
      expect(status, 422);
      expect(
        (body!['error']['details'] as Map).keys,
        containsAll(['page', 'pageSize']),
      );

      (status, _, _) = await send(
        'GET',
        '/api/v1/users?page=abc',
        token: adminToken,
      );
      expect(status, 400);
    });

    test('departmentId: set, filter, clear, and owner checks', () async {
      var (status, body, _) = await send(
        'POST',
        '/api/v1/departments',
        json: {'name': 'Engineering'},
        token: adminToken,
      );
      expect(status, 201);
      final dept = body!['data']['id'] as int;

      (status, body, _) = await send(
        'POST',
        '/api/v1/users',
        json: {
          'name': 'Ada',
          'email': 'ada@test.io',
          'password': 'pass-1234',
          'departmentId': dept,
        },
        token: adminToken,
      );
      expect(status, 201);
      expect(body!['data']['departmentId'], dept);
      final id = body['data']['id'];
      await createUser('nodept@test.io');

      (status, body, _) = await send(
        'GET',
        '/api/v1/users?departmentId=$dept',
        token: adminToken,
      );
      expect((body!['data'] as List).map((u) => u['id']), [id]);

      (status, body, _) = await send(
        'PATCH',
        '/api/v1/users/$id',
        json: {'departmentId': null},
        token: adminToken,
      );
      expect(status, 200);
      expect(body!['data']['departmentId'], isNull);

      (status, body, _) = await send(
        'PATCH',
        '/api/v1/users/$id',
        json: {'departmentId': 999},
        token: adminToken,
      );
      expect(status, 422);
      expect(body!['error']['details'], contains('departmentId'));
    });

    test('an email used by an admin returns 409', () async {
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
        json: {'name': '', 'email': 'bad', 'password': 'short'},
        token: adminToken,
      );
      expect(status, 422);
      expect(
        (body!['error']['details'] as Map).keys,
        containsAll(['name', 'email', 'password']),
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
