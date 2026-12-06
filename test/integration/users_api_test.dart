import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

const _apiKey = 'test-key';

/// Runs against the real PostgreSQL *test* database (DB_TEST_NAME), using the
/// DB credentials from `.env`. Start it with `make db-up`.
void main() {
  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  final client = HttpClient();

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
    app = buildApp(
      const AppConfig(apiKey: _apiKey, logRequests: false),
      database: database,
    );
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  });

  tearDown(() => app.close());
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  Future<(int, Map<String, dynamic>?, HttpHeaders)> send(
    String method,
    String path, {
    Object? json,
    bool auth = false,
  }) async {
    final req = await client.openUrl(method, base.resolve(path));
    if (auth) req.headers.set('x-api-key', _apiKey);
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

  test('GET /health', () async {
    final (status, body, headers) = await send('GET', '/health');
    expect(status, 200);
    expect(body!['status'], 'ok');
    expect(headers.value('x-request-id'), isNotNull);
    expect(headers.value('access-control-allow-origin'), '*');
  });

  test('full CRUD on /api/v1/users', () async {
    var (status, body, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': 'ada@example.com'},
      auth: true,
    );
    expect(status, 201);
    final id = body!['data']['id'];

    (status, body, _) = await send('GET', '/api/v1/users');
    expect(status, 200);
    expect(body!['data'], hasLength(1));

    (status, body, _) = await send(
      'PATCH',
      '/api/v1/users/$id',
      json: {'name': 'Grace'},
      auth: true,
    );
    expect(status, 200);
    expect(body!['data']['name'], 'Grace');

    (status, body, _) = await send('DELETE', '/api/v1/users/$id', auth: true);
    expect(status, 204);

    (status, body, _) = await send('GET', '/api/v1/users/$id');
    expect(status, 404);
  });

  test('GET /health reports the database', () async {
    final (status, body, _) = await send('GET', '/health');
    expect(status, 200);
    expect(body!['database'], 'up');
  });

  test('duplicate email returns 409', () async {
    final user = {'name': 'Ada', 'email': 'ada@example.com'};
    var (status, _, _) = await send(
      'POST',
      '/api/v1/users',
      json: user,
      auth: true,
    );
    expect(status, 201);
    (status, _, _) = await send(
      'POST',
      '/api/v1/users',
      json: user,
      auth: true,
    );
    expect(status, 409);
  });

  test('writes require x-api-key', () async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': 'ada@example.com'},
    );
    expect(status, 401);
    expect(body!['error']['message'], contains('x-api-key'));
  });

  test('validation errors return 422 with details', () async {
    final (status, body, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': '', 'email': 'bad'},
      auth: true,
    );
    expect(status, 422);
    expect(body!['error']['details'], containsPair('email', isA<String>()));
  });

  test('invalid JSON returns 400', () async {
    final req = await client.postUrl(base.resolve('/api/v1/users'));
    req.headers.set('x-api-key', _apiKey);
    req.write('{oops');
    final res = await req.close();
    await res.drain<void>();
    expect(res.statusCode, 400);
  });

  test('non-numeric id returns 400', () async {
    final (status, _, _) = await send('GET', '/api/v1/users/abc');
    expect(status, 400);
  });

  test('unknown route returns JSON 404', () async {
    final (status, body, headers) = await send('GET', '/nope');
    expect(status, 404);
    expect(body!['error']['status'], 404);
    expect(headers.value('x-request-id'), isNotNull);
  });

  test('CORS preflight returns 204', () async {
    final (status, _, headers) = await send('OPTIONS', '/api/v1/users');
    expect(status, 204);
    expect(headers.value('access-control-allow-methods'), contains('POST'));
  });
}
