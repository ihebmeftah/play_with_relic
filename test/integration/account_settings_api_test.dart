import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:play_with_relic/play_with_relic.dart';
import 'package:play_with_relic/src/core/storage/file_avatar_storage.dart';
import 'package:play_with_relic/src/services/geo_locator.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Account settings (profile, password, avatar) and signed-in sessions,
/// against the real test DB (`make db-up`).
void main() {
  const config = AppConfig(
    logRequests: false,
    auth: AuthConfig(
      bcryptCost: 4,
      adminEmail: 'admin@test.io',
      adminPassword: 'admin-pass-1',
    ),
  );
  const chromeMac =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
  const safariIphone =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 '
      'Mobile/15E148 Safari/604.1';
  final png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13];

  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  late Directory uploads;
  final client = HttpClient();

  Future<(int, Map<String, dynamic>?, HttpClientResponse, List<int>)> send(
    String method,
    String path, {
    Object? json,
    String? token,
    String? userAgent,
    (String, List<int>)? upload,
  }) async {
    final req = await client.openUrl(method, base.resolve(path));
    if (token != null) req.headers.set('authorization', 'Bearer $token');
    if (userAgent != null) req.headers.set('user-agent', userAgent);
    if (json != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(json));
    }
    if (upload case (final filename, final bytes)) {
      const boundary = 'test-boundary-7MA4YWxkTrZu0gW';
      req.headers.set(
        'content-type',
        'multipart/form-data; boundary=$boundary',
      );
      req
        ..add(
          utf8.encode(
            '--$boundary\r\n'
            'Content-Disposition: form-data; name="file"; '
            'filename="$filename"\r\n'
            'Content-Type: application/octet-stream\r\n\r\n',
          ),
        )
        ..add(bytes)
        ..add(utf8.encode('\r\n--$boundary--\r\n'));
    }
    final res = await req.close();
    final bytes = await res.fold(<int>[], (all, c) => all..addAll(c));
    final isJson = res.headers.contentType?.mimeType == 'application/json';
    return (
      res.statusCode,
      isJson && bytes.isNotEmpty
          ? jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>
          : null,
      res,
      bytes,
    );
  }

  /// Signs in from [userAgent]: (access token, refresh token).
  Future<(String, String)> login(
    String email,
    String password, {
    String userAgent = chromeMac,
  }) async {
    final (status, body, _, _) = await send(
      'POST',
      '/api/v1/auth/login',
      json: {'email': email, 'password': password},
      userAgent: userAgent,
    );
    expect(status, 200, reason: 'login as $email');
    final data = body!['data'] as Map<String, dynamic>;
    return (data['accessToken'] as String, data['refreshToken'] as String);
  }

  Future<String> createUser(String adminToken, String email) async {
    final (status, _, _, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': email, 'password': 'user-pass-1'},
      token: adminToken,
    );
    expect(status, 201);
    return (await login(email, 'user-pass-1')).$1;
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
    uploads = await Directory.systemTemp.createTemp('avatars');
    app = buildApp(
      config,
      database: database,
      geoLocator: const LocalOnlyGeoLocator(),
      avatarStorage: FileAvatarStorage(uploads),
    );
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  });

  tearDown(() async {
    await app.close();
    await uploads.delete(recursive: true);
  });
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  group('profile', () {
    test('PATCH /auth/me renames and changes email (both roles)', () async {
      final (admin, _) = await login('admin@test.io', 'admin-pass-1');
      var (status, body, _, _) = await send(
        'PATCH',
        '/api/v1/auth/me',
        json: {'name': ' Boss ', 'email': 'BOSS@test.io'},
        token: admin,
      );
      expect(status, 200);
      expect(body!['data']['name'], 'Boss');
      expect(body['data']['email'], 'boss@test.io');
      expect(body['data']['avatarUrl'], isNull);
      expect(body['data']['updatedAt'], isNotNull);

      final user = await createUser(admin, 'ada@test.io');
      (status, body, _, _) = await send(
        'PATCH',
        '/api/v1/auth/me',
        json: {'name': 'Ada L.'},
        token: user,
      );
      expect(status, 200);
      expect(body!['data']['role'], 'user');
      expect(body['data']['name'], 'Ada L.');
    });

    test('409 for a taken email, 422 for nothing or bad input', () async {
      final (admin, _) = await login('admin@test.io', 'admin-pass-1');
      final user = await createUser(admin, 'ada@test.io');
      var (status, _, _, _) = await send(
        'PATCH',
        '/api/v1/auth/me',
        json: {'email': 'admin@test.io'},
        token: user,
      );
      expect(status, 409);
      for (final json in [
        <String, dynamic>{},
        {'email': 'nope'},
        {'name': '   '},
      ]) {
        (status, _, _, _) = await send(
          'PATCH',
          '/api/v1/auth/me',
          json: json,
          token: user,
        );
        expect(status, 422, reason: '$json');
      }
      (status, _, _, _) = await send(
        'PATCH',
        '/api/v1/auth/me',
        json: {'name': 'X'},
      );
      expect(status, 401);
    });
  });

  group('password', () {
    test('changes it and signs out the other sessions only', () async {
      final (laptop, laptopRefresh) = await login(
        'admin@test.io',
        'admin-pass-1',
      );
      final (phone, phoneRefresh) = await login(
        'admin@test.io',
        'admin-pass-1',
        userAgent: safariIphone,
      );

      var (status, body, _, _) = await send(
        'POST',
        '/api/v1/auth/me/password',
        json: {'currentPassword': 'wrong', 'newPassword': 'new-pass-123'},
        token: laptop,
      );
      expect(status, 422);
      expect(body!['error']['details'], contains('currentPassword'));

      (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/me/password',
        json: {
          'currentPassword': 'admin-pass-1',
          'newPassword': 'new-pass-123',
        },
        token: laptop,
      );
      expect(status, 204);

      // This device keeps working; the phone is out (access + refresh).
      (status, _, _, _) = await send('GET', '/api/v1/auth/me', token: laptop);
      expect(status, 200);
      (status, _, _, _) = await send('GET', '/api/v1/auth/me', token: phone);
      expect(status, 401);
      (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': phoneRefresh},
      );
      expect(status, 401);
      (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': laptopRefresh},
      );
      expect(status, 200);

      // Old password refused, new one works.
      (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'admin@test.io', 'password': 'admin-pass-1'},
      );
      expect(status, 401);
      await login('admin@test.io', 'new-pass-123');
    });
  });

  group('avatar', () {
    test('upload, serve, replace and remove', () async {
      final (token, _) = await login('admin@test.io', 'admin-pass-1');
      var (status, body, _, _) = await send(
        'PUT',
        '/api/v1/auth/me/avatar',
        token: token,
        upload: ('me.png', png),
      );
      expect(status, 200);
      final url = body!['data']['avatarUrl'] as String;
      expect(url, matches(RegExp(r'^/api/v1/avatars/[0-9a-f]{32}\.png$')));

      // /auth/me reports it; the file is public and cacheable.
      (status, body, _, _) = await send('GET', '/api/v1/auth/me', token: token);
      expect(body!['data']['avatarUrl'], url);
      final (fileStatus, _, res, bytes) = await send('GET', url);
      expect(fileStatus, 200);
      expect(res.headers.contentType?.mimeType, 'image/png');
      expect(res.headers.value('cache-control'), contains('immutable'));
      expect(bytes, png);

      // A new upload replaces (and deletes) the old file.
      (status, body, _, _) = await send(
        'PUT',
        '/api/v1/auth/me/avatar',
        token: token,
        upload: ('me.jpg', [0xFF, 0xD8, 0xFF, 0xE0, 1, 2]),
      );
      expect(status, 200);
      expect(body!['data']['avatarUrl'], endsWith('.jpg'));
      expect((await send('GET', url)).$1, 404);
      expect(uploads.listSync(), hasLength(1));

      (status, body, _, _) = await send(
        'DELETE',
        '/api/v1/auth/me/avatar',
        token: token,
      );
      expect(status, 200);
      expect(body!['data']['avatarUrl'], isNull);
      expect(uploads.listSync(), isEmpty);
    });

    test('rejects non-images (422), huge files (413), no file (400)', () async {
      final (token, _) = await login('admin@test.io', 'admin-pass-1');
      var (status, body, _, _) = await send(
        'PUT',
        '/api/v1/auth/me/avatar',
        token: token,
        upload: ('evil.png', utf8.encode('<svg onload="x()"/>')),
      );
      expect(status, 422);
      expect(body!['error']['details'], contains('file'));

      // The server answers 413 as soon as the limit is crossed and closes
      // the connection, so the client may fail mid-upload instead of
      // reading that answer: both mean "refused".
      try {
        (status, _, _, _) = await send(
          'PUT',
          '/api/v1/auth/me/avatar',
          token: token,
          upload: ('big.png', [...png, ...List.filled(3 * 1024 * 1024, 0)]),
        );
        expect(status, 413);
      } on IOException {
        // Connection closed by the server while still sending.
      }

      (status, _, _, _) = await send(
        'PUT',
        '/api/v1/auth/me/avatar',
        token: token,
        json: {'file': 'x'},
      );
      expect(status, anyOf(400, 415));

      expect((await send('GET', '/api/v1/avatars/../../etc/passwd')).$1, 404);
      expect(uploads.listSync(), isEmpty);
    });

    test('team members and inbox contacts carry avatarUrl', () async {
      final (admin, _) = await login('admin@test.io', 'admin-pass-1');
      final user = await createUser(admin, 'ada@test.io');
      final (_, body, _, _) = await send(
        'PUT',
        '/api/v1/auth/me/avatar',
        token: user,
        upload: ('me.png', png),
      );
      final url = body!['data']['avatarUrl'];
      final (_, users, _, _) = await send('GET', '/api/v1/users', token: admin);
      expect(users!['data'][0]['avatarUrl'], url);
      final (_, inbox, _, _) = await send(
        'GET',
        '/api/v1/inbox/conversations',
        token: admin,
      );
      expect(inbox!['data'][0]['contact']['avatarUrl'], url);
    });
  });

  group('sessions', () {
    test('lists my devices, current first, with device and place', () async {
      final (laptop, _) = await login('admin@test.io', 'admin-pass-1');
      await login('admin@test.io', 'admin-pass-1', userAgent: safariIphone);
      // Another account's session is not listed.
      await createUser(laptop, 'ada@test.io');

      final (status, body, _, _) = await send(
        'GET',
        '/api/v1/auth/sessions',
        token: laptop,
      );
      expect(status, 200);
      final list = (body!['data'] as List).cast<Map<String, dynamic>>();
      expect(list, hasLength(2));
      expect(list[0]['current'], isTrue);
      expect(list[0]['device'], {
        'label': 'Chrome on macOS',
        'browser': 'Chrome',
        'os': 'macOS',
        'type': 'desktop',
      });
      expect(list[0]['ipAddress'], '127.0.0.1');
      expect(list[0]['location'], 'Local network');
      expect(list[0]['online'], isFalse);
      expect(list[1]['current'], isFalse);
      expect(list[1]['device']['label'], 'Safari on iOS');
      expect(list[1]['device']['type'], 'mobile');
      expect(list[1].keys, containsAll(['createdAt', 'lastActiveAt']));
    });

    test('force logout of another device kills its token and socket', () async {
      final (laptop, _) = await login('admin@test.io', 'admin-pass-1');
      final (phone, phoneRefresh) = await login(
        'admin@test.io',
        'admin-pass-1',
        userAgent: safariIphone,
      );

      // The laptop's socket hears about sessions; the phone's gets kicked.
      final laptopWs = await _connect(base, laptop);
      final phoneWs = await _connect(base, phone);

      var (_, body, _, _) = await send(
        'GET',
        '/api/v1/auth/sessions',
        token: laptop,
      );
      final sessions = (body!['data'] as List).cast<Map<String, dynamic>>();
      expect(sessions.map((s) => s['online']), [true, true]);
      final phoneId = sessions.firstWhere((s) => s['current'] == false)['id'];
      final laptopId = sessions.firstWhere((s) => s['current'] == true)['id'];

      var (status, _, _, _) = await send(
        'DELETE',
        '/api/v1/auth/sessions/$laptopId',
        token: laptop,
      );
      expect(status, 400); // that's what sign-out is for

      (status, _, _, _) = await send(
        'DELETE',
        '/api/v1/auth/sessions/$phoneId',
        token: laptop,
      );
      expect(status, 204);

      expect(
        (await _nextOf(phoneWs.$2, 'sessionRevoked'))['type'],
        'sessionRevoked',
      );
      await phoneWs.$2.rest.drain<void>().timeout(const Duration(seconds: 5));
      expect(phoneWs.$1.closeCode, 4410);
      final changed = await _nextOf(laptopWs.$2, 'sessions');
      expect(changed['data']['reason'], 'revoked');

      (status, _, _, _) = await send('GET', '/api/v1/auth/me', token: phone);
      expect(status, 401);
      (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/refresh',
        json: {'refreshToken': phoneRefresh},
      );
      expect(status, 401);
      // A socket opened with the dead token is closed straight away.
      final retry = await WebSocket.connect(
        'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
      );
      retry.add(jsonEncode({'type': 'auth', 'token': phone}));
      await retry.drain<void>().timeout(const Duration(seconds: 5));
      expect(retry.closeCode, 4410);

      (status, _, _, _) = await send(
        'DELETE',
        '/api/v1/auth/sessions/$phoneId',
        token: laptop,
      );
      expect(status, 404); // already ended

      await laptopWs.$1.close();
    });

    test('a new sign-in is announced to the open devices', () async {
      final (laptop, _) = await login('admin@test.io', 'admin-pass-1');
      final laptopWs = await _connect(base, laptop);
      await login('admin@test.io', 'admin-pass-1', userAgent: safariIphone);
      final frame = await _nextOf(laptopWs.$2, 'sessions');
      expect(frame['data'], {
        'reason': 'created',
        'device': 'Safari on iOS',
        'location': 'Local network',
      });
      await laptopWs.$1.close();
    });

    test('sign out all others; another account is untouched', () async {
      final (laptop, _) = await login('admin@test.io', 'admin-pass-1');
      await login('admin@test.io', 'admin-pass-1', userAgent: safariIphone);
      await login('admin@test.io', 'admin-pass-1');
      final user = await createUser(laptop, 'ada@test.io');

      var (status, body, _, _) = await send(
        'DELETE',
        '/api/v1/auth/sessions',
        token: laptop,
      );
      expect(status, 200);
      expect(body!['data'], {'revoked': 2});

      (status, body, _, _) = await send(
        'GET',
        '/api/v1/auth/sessions',
        token: laptop,
      );
      expect((body!['data'] as List).single['current'], isTrue);
      (status, _, _, _) = await send('GET', '/api/v1/auth/me', token: user);
      expect(status, 200);

      // Someone else's session id is 404.
      (status, body, _, _) = await send(
        'GET',
        '/api/v1/auth/sessions',
        token: user,
      );
      final userSession = (body!['data'] as List).single['id'];
      (status, _, _, _) = await send(
        'DELETE',
        '/api/v1/auth/sessions/$userSession',
        token: laptop,
      );
      expect(status, 404);
    });

    test('logout ends the session', () async {
      final (laptop, _) = await login('admin@test.io', 'admin-pass-1');
      final (phone, phoneRefresh) = await login(
        'admin@test.io',
        'admin-pass-1',
        userAgent: safariIphone,
      );
      var (status, _, _, _) = await send(
        'POST',
        '/api/v1/auth/logout',
        json: {'refreshToken': phoneRefresh},
      );
      expect(status, 204);
      (status, _, _, _) = await send('GET', '/api/v1/auth/me', token: phone);
      expect(status, 401);
      final (_, body, _, _) = await send(
        'GET',
        '/api/v1/auth/sessions',
        token: laptop,
      );
      expect(body!['data'] as List, hasLength(1));
    });
  });
}

/// A socket authenticated with [token]; its frames in a queue.
Future<(WebSocket, StreamQueue<Map<String, dynamic>>)> _connect(
  Uri base,
  String token,
) async {
  final ws = await WebSocket.connect(
    'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
  );
  final frames = StreamQueue(
    ws.map((f) => jsonDecode(f as String) as Map<String, dynamic>),
  );
  ws.add(jsonEncode({'type': 'auth', 'token': token}));
  final ready = await frames.next.timeout(const Duration(seconds: 5));
  expect(ready['type'], 'ready');
  return (ws, frames);
}

/// The next frame of [type], skipping others.
Future<Map<String, dynamic>> _nextOf(
  StreamQueue<Map<String, dynamic>> frames,
  String type,
) async {
  while (true) {
    final frame = await frames.next.timeout(const Duration(seconds: 5));
    if (frame['type'] == type) return frame;
  }
}
