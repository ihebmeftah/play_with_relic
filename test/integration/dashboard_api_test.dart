import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// `GET /api/v1/dashboard` against the real test DB.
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

  test('401 without a token; 422 on a bad day', () async {
    expect((await send('GET', '/api/v1/dashboard')).$1, 401);
    final (status, body) = await send(
      'GET',
      '/api/v1/dashboard?today=tomorrow',
      token: admin,
    );
    expect(status, 422);
    expect(body!['error']['details'], contains('today'));
  });

  test('admin: whole workspace, team stats', () async {
    final (ada, _) = await user('ada@test.io');
    final web = await create('/api/v1/projects', {
      'name': 'Web',
      'status': 'active',
    }, admin);
    await create('/api/v1/tasks', {
      'title': 'Late',
      'projectId': web,
      'assigneeId': ada,
      'dueDate': '2026-12-20',
    }, admin);
    await create('/api/v1/tasks', {
      'title': 'Done',
      'projectId': web,
      'status': 'done',
    }, admin);
    await create('/api/v1/tasks', {'title': 'Someday'}, admin);

    final (status, body) = await send(
      'GET',
      '/api/v1/dashboard?today=2026-12-22',
      token: admin,
    );
    expect(status, 200);
    final d = body!['data'] as Map<String, dynamic>;
    expect(d['today'], '2026-12-22');
    expect(d['scope'], {'tasks': 'all', 'projects': 'all'});
    expect(d['tasks']['total'], 3);
    expect(d['tasks']['overdue'], 1);
    expect(d['tasks']['byStatus'], {
      'todo': 2,
      'inProgress': 0,
      'inReview': 0,
      'done': 1,
    });
    expect(d['tasks']['completedThisWeek'], 1);
    expect(d['projects']['total'], 1);
    expect(d['projects']['byStatus']['active'], 1);
    final focus = d['focus'] as List;
    expect(focus.single['title'], 'Late');
    expect(focus.single['project']['name'], 'Web');
    expect(focus.single['assignee']['id'], ada);
    expect(d['activeProjects'], [
      {
        'id': web,
        'name': 'Web',
        'status': 'active',
        'priority': 'medium',
        'dueDate': null,
        'taskCount': 2,
        'doneCount': 1,
      },
    ]);
    expect(d['team'], {'members': 1, 'active': 1, 'online': 0});
  });

  test('user: own tasks and projects, team only with users.*', () async {
    final (ada, adaToken) = await user('ada@test.io');
    final (_, maxToken) = await user('max@test.io', [
      'users.view',
      'tasks.viewAll',
    ]);
    final web = await create('/api/v1/projects', {'name': 'Web'}, admin);
    await create('/api/v1/projects', {'name': 'Other'}, admin);
    await create('/api/v1/tasks', {
      'title': 'Mine',
      'projectId': web,
      'assigneeId': ada,
      'priority': 'urgent',
    }, admin);
    await create('/api/v1/tasks', {
      'title': 'Theirs',
      'projectId': web,
      'priority': 'urgent',
    }, admin);

    var (status, body) = await send(
      'GET',
      '/api/v1/dashboard',
      token: adaToken,
    );
    expect(status, 200);
    var d = body!['data'] as Map<String, dynamic>;
    expect(d['scope'], {'tasks': 'assigned', 'projects': 'own'});
    expect(d['tasks']['total'], 1);
    expect([for (final t in d['focus'] as List) t['title']], ['Mine']);
    expect([for (final p in d['activeProjects'] as List) p['name']], ['Web']);
    expect(d['activeProjects'][0]['taskCount'], 1);
    expect(d['team'], isNull);

    (status, body) = await send('GET', '/api/v1/dashboard', token: maxToken);
    d = body!['data'] as Map<String, dynamic>;
    expect(d['scope'], {'tasks': 'all', 'projects': 'own'});
    expect(d['tasks']['total'], 2);
    expect(d['projects']['total'], 0);
    expect(d['team']['members'], 2);
  });
}
