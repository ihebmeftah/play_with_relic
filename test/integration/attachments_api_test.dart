import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Uploads, attachments of projects / tasks / messages and message
/// deletion, against the real test DB (`make db-up`) and a temp folder.
void main() {
  late AppConfig config;
  late Directory uploads;
  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  late String admin;
  final client = HttpClient();
  const webm = [0x1A, 0x45, 0xDF, 0xA3, 1, 2, 3];

  Future<(int, Map<String, dynamic>?)> send(
    String method,
    String path, {
    Object? json,
    required String token,
  }) async {
    final req = await client.openUrl(method, base.resolve(path));
    req.headers.set('authorization', 'Bearer $token');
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

  Future<(int, Map<String, dynamic>)> upload(
    String token, {
    List<int> bytes = const [1, 2, 3],
    String name = 'brief.pdf',
    String type = 'application/pdf',
    Map<String, String> fields = const {},
  }) async {
    const boundary = 'test-boundary';
    final req = await client.postUrl(base.resolve('/api/v1/attachments'));
    req.headers
      ..set('authorization', 'Bearer $token')
      ..set('content-type', 'multipart/form-data; boundary=$boundary');
    for (final MapEntry(:key, :value) in fields.entries) {
      req.write(
        '--$boundary\r\ncontent-disposition: form-data; name="$key"\r\n\r\n'
        '$value\r\n',
      );
    }
    req
      ..write(
        '--$boundary\r\ncontent-disposition: form-data; name="file"; '
        'filename="$name"\r\ncontent-type: $type\r\n\r\n',
      )
      ..add(bytes)
      ..write('\r\n--$boundary--\r\n');
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    return (res.statusCode, jsonDecode(text) as Map<String, dynamic>);
  }

  Future<int> uploaded(String token) async {
    final (status, body) = await upload(token);
    expect(status, 201, reason: '$body');
    return body['data']['id'] as int;
  }

  Future<(int, List<int>, HttpHeaders)> download(
    String path,
    String token,
  ) async {
    final req = await client.getUrl(base.resolve(path));
    req.headers.set('authorization', 'Bearer $token');
    final res = await req.close();
    return (
      res.statusCode,
      await res.fold(<int>[], (all, chunk) => all..addAll(chunk)),
      res.headers,
    );
  }

  Future<String> login(String email, String password) async {
    final req = await client.postUrl(base.resolve('/api/v1/auth/login'));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode({'email': email, 'password': password}));
    final res = await req.close();
    final body = jsonDecode(await res.transform(utf8.decoder).join()) as Map;
    expect(res.statusCode, 200);
    return body['data']['accessToken'] as String;
  }

  Future<(int, String)> user(String email, [List<String>? permissions]) async {
    final (status, body) = await send(
      'POST',
      '/api/v1/users',
      json: {
        'name': 'Ada',
        'email': email,
        'password': 'user-pass-1',
        'permissions': ?permissions,
      },
      token: admin,
    );
    expect(status, 201);
    return (body!['data']['id'] as int, await login(email, 'user-pass-1'));
  }

  int filesOnDisk() {
    final dir = Directory('${uploads.path}/attachments');
    return dir.existsSync() ? dir.listSync().length : 0;
  }

  setUpAll(() async {
    uploads = Directory.systemTemp.createTempSync('attachments_test');
    config = AppConfig(
      logRequests: false,
      uploadsDir: uploads.path,
      auth: const AuthConfig(
        bcryptCost: 4,
        adminEmail: 'admin@test.io',
        adminPassword: 'admin-pass-1',
      ),
    );
    final dbConfig = AppConfig.load().database.forTests();
    database = openDatabase(dbConfig);
    if (!await database.ping()) fail('Test DB unreachable: run `make db-up`.');
    await migrateDatabase(database);
  });

  setUp(() async {
    await database.session.run(
      'TRUNCATE refresh_tokens, users, admins RESTART IDENTITY CASCADE',
    );
    final dir = Directory('${uploads.path}/attachments');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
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
    uploads.deleteSync(recursive: true);
  });

  for (final kind in ['projects', 'tasks']) {
    test('$kind: attach on create, download, add/remove, delete', () async {
      final title = kind == 'projects' ? 'name' : 'title';
      final first = await uploaded(admin);
      var (status, body) = await send(
        'POST',
        '/api/v1/$kind',
        json: {
          title: 'Apollo',
          'attachmentIds': [first],
        },
        token: admin,
      );
      expect(status, 201, reason: '$body');
      final id = body!['data']['id'];
      final file = body['data']['attachments'][0] as Map;
      expect(file['fileName'], 'brief.pdf');
      expect(file['size'], 3);
      expect(file['url'], '/api/v1/$kind/$id/attachments/$first');
      expect(file.containsKey('storageKey'), isFalse);

      final (code, bytes, headers) = await download(
        file['url'] as String,
        admin,
      );
      expect(code, 200);
      expect(bytes, [1, 2, 3]);
      expect(headers.contentType?.mimeType, 'application/pdf');
      expect(headers.value('content-disposition'), startsWith('attachment;'));
      expect(headers.value('x-content-type-options'), 'nosniff');

      // A member who can't see it can't download it either.
      final (_, ada) = await user('ada@test.io');
      final (hidden, _, _) = await download(file['url'] as String, ada);
      expect(hidden, 404);

      // An update that doesn't mention files keeps them.
      (status, body) = await send(
        'PATCH',
        '/api/v1/$kind/$id',
        json: {'description': 'x'},
        token: admin,
      );
      expect(body!['data']['attachments'], hasLength(1));

      final second = await uploaded(admin);
      (status, body) = await send(
        'PATCH',
        '/api/v1/$kind/$id',
        json: {
          'addAttachmentIds': [second],
          'removeAttachmentIds': [first],
        },
        token: admin,
      );
      expect(status, 200, reason: '$body');
      expect([for (final a in body!['data']['attachments']) a['id']], [second]);
      expect(filesOnDisk(), 1);
      (status, body) = await send('GET', '/api/v1/$kind', token: admin);
      expect(body!['data'][0]['attachments'], hasLength(1));

      (status, _) = await send('DELETE', '/api/v1/$kind/$id', token: admin);
      expect(status, 204);
      expect(filesOnDisk(), 0);
    });
  }

  test('deleting a project deletes the files of its tasks', () async {
    var (_, body) = await send(
      'POST',
      '/api/v1/projects',
      json: {'name': 'Apollo'},
      token: admin,
    );
    final project = body!['data']['id'];
    (_, body) = await send(
      'POST',
      '/api/v1/tasks',
      json: {
        'title': 'T',
        'projectId': project,
        'attachmentIds': [await uploaded(admin)],
      },
      token: admin,
    );
    expect(filesOnDisk(), 1);
    await send('DELETE', '/api/v1/projects/$project', token: admin);
    expect(filesOnDisk(), 0);
  });

  test("someone else's upload can't be attached; bad uploads are 422/400; "
      'a staged one can be discarded', () async {
    final (_, ada) = await user('ada@test.io', ['tasks.create']);
    final mine = await uploaded(admin);
    var (status, body) = await send(
      'POST',
      '/api/v1/tasks',
      json: {
        'title': 'T',
        'attachmentIds': [mine],
      },
      token: ada,
    );
    expect(status, 422);
    expect(body!['error']['details'], contains('attachmentIds'));

    (status, _) = await send('DELETE', '/api/v1/attachments/$mine', token: ada);
    expect(status, 404);
    (status, _) = await send(
      'DELETE',
      '/api/v1/attachments/$mine',
      token: admin,
    );
    expect(status, 204);
    expect(filesOnDisk(), 0);

    (status, _) = await upload(admin, fields: {'kind': 'voice'});
    expect(status, 422); // not audio
    (status, _) = await upload(admin, fields: {'kind': 'video'});
    expect(status, 422);
    (status, _) = await upload(admin, bytes: const []);
    expect(status, 422);
  });

  test('messages: voice without text, participants only, delete', () async {
    final (adaId, ada) = await user('ada@test.io');
    final (_, bob) = await user('bob@test.io');

    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
    );
    final frames = StreamQueue(
      ws.map((f) => jsonDecode(f as String) as Map<String, dynamic>),
    );
    ws.add(jsonEncode({'type': 'auth', 'token': ada}));
    Future<Map<String, dynamic>> next(String type) async {
      while (true) {
        final f = await frames.next.timeout(const Duration(seconds: 5));
        if (f['type'] == type) return f['data'] as Map<String, dynamic>;
      }
    }

    var (status, voice) = await upload(
      admin,
      bytes: webm,
      name: 'voice.webm',
      type: 'audio/webm',
      fields: {'kind': 'voice', 'durationMs': '2400'},
    );
    expect(status, 201, reason: '$voice');
    final path = '/api/v1/inbox/conversations/user/$adaId/messages';
    var (_, body) = await send(
      'POST',
      path,
      json: {'body': '  '},
      token: admin,
    );
    expect(body!['error']['details'], contains('body'));
    (status, body) = await send(
      'POST',
      path,
      json: {
        'attachmentIds': [voice['data']['id']],
      },
      token: admin,
    );
    expect(status, 201, reason: '$body');
    final id = body!['data']['id'];
    final pushed = await next('message');
    expect(pushed['attachments'][0]['kind'], 'voice');
    expect(pushed['attachments'][0]['durationMs'], 2400);

    final url = pushed['attachments'][0]['url'] as String;
    var (code, bytes, _) = await download(url, ada);
    expect(code, 200);
    expect(bytes, webm);
    (code, _, _) = await download(url, bob);
    expect(code, 404);

    (status, _) = await send(
      'DELETE',
      '/api/v1/inbox/messages/$id',
      token: ada,
    );
    expect(status, 403); // received, not sent
    (status, _) = await send(
      'DELETE',
      '/api/v1/inbox/messages/$id',
      token: bob,
    );
    expect(status, 404);
    (status, body) = await send(
      'DELETE',
      '/api/v1/inbox/messages/$id',
      token: admin,
    );
    expect(status, 200);
    final marker = await next('messageDeleted');
    expect(marker['id'], id);
    expect(marker['deletedAt'], isNotNull);
    expect(marker['attachments'], isEmpty);
    (code, _, _) = await download(url, ada);
    expect(code, 404);
    (_, body) = await send('GET', '/api/v1/inbox/unread-count', token: ada);
    expect(body!['data']['count'], 0);
    (_, body) = await send(
      'GET',
      '/api/v1/inbox/conversations/admin/1/messages',
      token: ada,
    );
    expect(body!['data'].single['deletedAt'], isNotNull);
    await ws.close();

    // Deleting an account removes the files of its conversations.
    expect(filesOnDisk(), 1);
    (status, _) = await send('DELETE', '/api/v1/users/$adaId', token: admin);
    expect(status, 204);
    expect(filesOnDisk(), 0);
  });
}
