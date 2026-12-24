import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Checks the API docs endpoints, and that every operation documented in the
/// OpenAPI spec is a real route (so the hand-written spec cannot drift into
/// documenting paths that do not exist).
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
    await database.session.run(
      'TRUNCATE refresh_tokens, users, departments, admins '
      'RESTART IDENTITY CASCADE',
    );
    app = buildApp(const AppConfig(logRequests: false), database: database);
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

  Future<(int, String, HttpHeaders)> send(String method, String path) async {
    final req = await client.openUrl(method, base.resolve(path));
    final res = await req.close();
    return (
      res.statusCode,
      await res.transform(utf8.decoder).join(),
      res.headers,
    );
  }

  test('GET /openapi.json returns an OpenAPI 3.1 document', () async {
    final (status, text, headers) = await send('GET', '/openapi.json');
    expect(status, 200);
    expect(headers.contentType?.mimeType, 'application/json');
    final spec = jsonDecode(text) as Map<String, dynamic>;
    expect(spec['openapi'], '3.1.0');
    expect(spec['paths'], contains('/api/v1/users/{id}'));
    expect(spec['paths'], contains('/api/v1/auth/login'));
  });

  test('GET /docs serves the Swagger UI page', () async {
    final (status, text, headers) = await send('GET', '/docs');
    expect(status, 200);
    expect(headers.contentType?.mimeType, 'text/html');
    expect(text, contains('SwaggerUIBundle'));
    expect(text, contains("url: '/openapi.json'"));
  });

  test('every documented operation is a real route', () async {
    final paths = buildOpenApiSpec()['paths']! as Map<String, Object?>;
    const methods = {'get', 'post', 'put', 'patch', 'delete'};

    for (final MapEntry(key: path, value: item) in paths.entries) {
      final concrete = path
          .replaceAll('{id}', '1')
          .replaceAll('{role}', 'user')
          .replaceAll('{contactId}', '1')
          .replaceAll('{attachmentId}', '1')
          .replaceAll('{type}', 'tasks');
      for (final method in (item! as Map<String, Object?>).keys) {
        if (!methods.contains(method)) continue;
        final (status, text, _) = await send(method.toUpperCase(), concrete);
        final label = '${method.toUpperCase()} $path';
        expect(status, isNot(405), reason: '$label: method not routed');
        expect(text, isNot(contains('Route ')), reason: '$label: no route');
      }
    }
  });
}
