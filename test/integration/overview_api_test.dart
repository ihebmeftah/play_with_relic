import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Meetings, calendar, search and reports against the real test DB.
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

  Map<String, Object?> meeting(
    String title, {
    List<Object?> attendees = const [],
    int? projectId,
  }) => {
    'title': title,
    'startsAt': '2026-12-24T09:00:00+01:00',
    'endsAt': '2026-12-24T10:00:00+01:00',
    'projectId': projectId,
    'attendees': attendees,
  };

  test('meeting life cycle: create, see, edit, delete', () async {
    final (adaId, ada) = await user('ada@test.io', ['meetings.create']);
    final (bobId, bob) = await user('bob@test.io', []);

    // Scheduling needs the permission, and so does the people picker.
    expect(
      (await send(
        'POST',
        '/api/v1/meetings',
        json: meeting('x'),
        token: bob,
      )).$1,
      403,
    );
    expect((await send('GET', '/api/v1/meetings/people', token: bob)).$1, 403);
    final (_, people) = await send(
      'GET',
      '/api/v1/meetings/people',
      token: ada,
    );
    expect(people!['data'], hasLength(3));

    final (status, created) = await send(
      'POST',
      '/api/v1/meetings',
      json: meeting(
        'Sync',
        attendees: [
          {'role': 'admin', 'id': 1},
          {'role': 'user', 'id': bobId, 'required': false},
        ],
      ),
      token: ada,
    );
    expect(status, 201, reason: '$created');
    final data = created!['data'] as Map<String, dynamic>;
    final path = '/api/v1/meetings/${data['id']}';
    expect(data['startsAt'], '2026-12-24T08:00:00.000Z');
    expect(data['organizer']['id'], adaId);
    expect(
      [for (final a in data['attendees'] as List) a['required']],
      [true, false],
    );

    // Bob is invited: reads it, can't change it.
    final (_, seen) = await send('GET', path, token: bob);
    expect(seen!['data']['canEdit'], isFalse);
    expect((await send('DELETE', path, token: bob)).$1, 403);

    final (patched, body) = await send(
      'PATCH',
      path,
      json: {
        'location': 'Room A',
        'attendees': [
          {'role': 'user', 'id': bobId, 'required': true},
        ],
      },
      token: ada,
    );
    expect(patched, 200, reason: '$body');
    expect(body!['data']['location'], 'Room A');
    expect(body['data']['attendees'], hasLength(1));

    // Deleting the organizer keeps the meeting; deleting an attendee
    // takes them off it.
    expect(
      (await send('DELETE', '/api/v1/users/$adaId', token: admin)).$1,
      204,
    );
    expect(
      (await send('DELETE', '/api/v1/users/$bobId', token: admin)).$1,
      204,
    );
    final (_, left) = await send('GET', path, token: admin);
    expect(left!['data']['organizer'], isNull);
    expect(left['data']['attendees'], isEmpty);
    expect((await send('DELETE', path, token: admin)).$1, 204);
    expect((await send('GET', path, token: admin)).$1, 404);
  });

  test('meetings: 422 on bad input; other workspaces are 404', () async {
    final (status, body) = await send(
      'POST',
      '/api/v1/meetings',
      json: {
        ...meeting('x'),
        'endsAt': '2026-12-24T09:00:00+01:00',
        'attendees': <Object>[],
      },
      token: admin,
    );
    expect(status, 422);
    expect(body!['error']['details'], contains('endsAt'));

    final id = await create('/api/v1/meetings', meeting('Mine'), admin);
    final (_, other) = await send(
      'POST',
      '/api/v1/auth/register',
      json: {'name': 'O', 'email': 'o@test.io', 'password': 'other-pass-1'},
    );
    final stranger = other!['data']['accessToken'] as String;
    expect(
      (await send('GET', '/api/v1/meetings/$id', token: stranger)).$1,
      404,
    );
  });

  test('calendar and search return each kind, scoped', () async {
    final (adaId, ada) = await user('ada@test.io');
    final web = await create('/api/v1/projects', {
      'name': 'Web launch',
      'startDate': '2026-12-01',
      'dueDate': '2027-02-01',
    }, admin);
    await create('/api/v1/tasks', {
      'title': 'Launch page',
      'projectId': web,
      'assigneeId': adaId,
      'dueDate': '2026-12-31',
    }, admin);
    await create('/api/v1/tasks', {
      'title': 'Launch party',
      'dueDate': '2027-01-01',
    }, admin);
    await create('/api/v1/meetings', meeting('Launch sync'), admin);

    const month = '/api/v1/calendar?from=2026-12-01&to=2026-12-31';
    var (_, body) = await send('GET', month, token: admin);
    expect(body!['data']['projects'], hasLength(1));
    expect(body['data']['tasks'], hasLength(1));
    expect(body['data']['meetings'], hasLength(1));
    (_, body) = await send('GET', month, token: ada);
    expect(body!['data']['tasks'], hasLength(1));
    expect(body['data']['meetings'], isEmpty);
    expect(
      (await send('GET', '/api/v1/calendar?from=2026-12-01', token: ada)).$1,
      422,
    );

    (_, body) = await send('GET', '/api/v1/search?q=LAUNCH', token: admin);
    expect(body!['data']['tasks'], hasLength(2));
    expect(body['data']['projects'], hasLength(1));
    expect(body['data']['meetings'], hasLength(1));
    (_, body) = await send('GET', '/api/v1/search?q=launch', token: ada);
    expect(body!['data']['tasks'], hasLength(1));
    // Nothing found is an empty list, not an error.
    (_, body) = await send('GET', '/api/v1/tasks?search=zzz', token: admin);
    expect(body!['data'], isEmpty);
    (_, body) = await send('GET', '/api/v1/search?q=ada', token: admin);
    expect(body!['data']['people'].single['canMessage'], isTrue);
  });

  test('reports: preview and files', () async {
    final (_, ada) = await user('ada@test.io');
    await create('/api/v1/tasks', {'title': 'Écrire'}, admin);

    final (_, preview) = await send(
      'GET',
      '/api/v1/reports/tasks?utcOffset=60',
      token: admin,
    );
    expect(preview!['data']['rows'].single.first, 'Écrire');
    expect(preview['data']['generatedAt'], endsWith('UTC+01:00'));

    Future<(HttpHeaders, List<int>)> file(String type, String format) async {
      final req = await client.getUrl(
        base.resolve('/api/v1/reports/$type?format=$format'),
      );
      req.headers.set('authorization', 'Bearer $admin');
      final res = await req.close();
      expect(res.statusCode, 200);
      return (res.headers, [for (final chunk in await res.toList()) ...chunk]);
    }

    for (final type in ['tasks', 'projects', 'team', 'meetings']) {
      final (headers, csv) = await file(type, 'csv');
      expect(headers.contentType?.mimeType, 'text/csv');
      expect(
        headers.value('content-disposition'),
        allOf(startsWith('attachment'), contains('$type-report-')),
      );
      expect(utf8.decode(csv), contains(type == 'team' ? 'ada@test.io' : ','));
      expect((await file(type, 'docx')).$2.take(2), utf8.encode('PK'));
      expect((await file(type, 'pdf')).$2.take(4), utf8.encode('%PDF'));
    }

    Future<int> status(String path, String token) async =>
        (await send('GET', '/api/v1/reports/$path', token: token)).$1;
    expect(await status('team', ada), 403);
    expect(await status('payroll', admin), 404);
    expect(await status('tasks?format=xls', admin), 422);
    expect(await status('tasks?projectId=99', admin), 404);
    expect(await status('tasks?from=2026-02-01&to=2026-01-01', admin), 422);
  });
}
