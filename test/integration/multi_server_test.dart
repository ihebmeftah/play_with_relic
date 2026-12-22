import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:play_with_relic/play_with_relic.dart';
import 'package:play_with_relic/src/core/cache/key_value_store.dart';
import 'package:play_with_relic/src/core/messaging/message_bus.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Two API servers on one database, sharing a store + message bus: first
/// in memory (an in-process broker), then over the real Redis (`make
/// db-up`). Realtime events, presence, rate limits and caches must work
/// whichever server a client talks to.
void main() {
  const config = AppConfig(
    logRequests: false,
    geoIpLookup: false,
    auth: AuthConfig(
      bcryptCost: 4,
      adminEmail: 'admin@test.io',
      adminPassword: 'admin-pass-1',
    ),
  );

  late AppDatabase database;
  final client = HttpClient();

  setUpAll(() async {
    database = openDatabase(AppConfig.load().database.forTests());
    if (!await database.ping()) {
      fail('PostgreSQL test DB unreachable. Run `make db-up` first.');
    }
    await migrateDatabase(database);
  });
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  void scenario(
    String name,
    Future<(Infrastructure, Infrastructure)> Function() connect,
  ) => group(name, () {
    late Infrastructure infraA, infraB;
    late RelicApp appA, appB;
    late Uri a, b;
    late String admin;
    final sockets = <WebSocket>[];

    Future<(int, Map<String, dynamic>?)> send(
      Uri base,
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

    Future<String> login(Uri base, String email, String password) async {
      final (status, body) = await send(
        base,
        'POST',
        '/api/v1/auth/login',
        json: {'email': email, 'password': password},
      );
      expect(status, 200, reason: '$body');
      return body!['data']['accessToken'] as String;
    }

    /// Opens the realtime socket on [base]; frames as a queue.
    Future<(WebSocket, StreamQueue<Map<String, dynamic>>)> socket(
      Uri base,
      String token,
    ) async {
      final ws = await WebSocket.connect(
        'ws://127.0.0.1:${base.port}/api/v1/inbox/ws',
      );
      sockets.add(ws);
      final frames = StreamQueue(
        ws.map((f) => jsonDecode(f as String) as Map<String, dynamic>),
      );
      ws.add(jsonEncode({'type': 'auth', 'token': token}));
      expect((await frames.next)['type'], 'ready');
      return (ws, frames);
    }

    /// Skips frames until one of [type] (5 s at most).
    Future<Map<String, dynamic>> next(
      StreamQueue<Map<String, dynamic>> frames,
      String type,
    ) async {
      while (true) {
        final f = await frames.next.timeout(const Duration(seconds: 5));
        if (f['type'] == type) return f;
      }
    }

    setUp(() async {
      await database.session.run(
        'TRUNCATE refresh_tokens, sessions, users, admins '
        'RESTART IDENTITY CASCADE',
      );
      await bootstrapAdmin(config, database);
      (infraA, infraB) = await connect();
      appA = buildApp(config, database: database, infra: infraA);
      appB = buildApp(config, database: database, infra: infraB);
      final serverA = await appA.serve(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );
      final serverB = await appB.serve(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );
      a = Uri.parse('http://127.0.0.1:${serverA.port}');
      b = Uri.parse('http://127.0.0.1:${serverB.port}');
      admin = await login(a, 'admin@test.io', 'admin-pass-1');
    });

    tearDown(() async {
      for (final ws in sockets) {
        await ws.close();
      }
      sockets.clear();
      await appA.close();
      await appB.close();
      await infraA.close();
      await infraB.close();
    });

    Future<(int, String)> user(String email) async {
      final (status, body) = await send(
        a,
        'POST',
        '/api/v1/users',
        json: {'name': 'Ada', 'email': email, 'password': 'user-pass-1'},
        token: admin,
      );
      expect(status, 201);
      return (body!['data']['id'] as int, await login(b, email, 'user-pass-1'));
    }

    test('events and presence cross servers', () async {
      final (ada, adaToken) = await user('ada@test.io');
      final (_, adminFrames) = await socket(a, admin);
      final (adaSocket, adaFrames) = await socket(b, adaToken);

      // Ada came online on B: the admin, on A, hears it...
      final presence = await next(adminFrames, 'presence');
      expect(presence['data']['account'], {'role': 'user', 'id': ada});
      expect(presence['data']['online'], isTrue);
      // ...and A's REST answers know she is online.
      final (_, convs) = await send(
        a,
        'GET',
        '/api/v1/inbox/conversations',
        token: admin,
      );
      final contact = (convs!['data'] as List).single['contact'];
      expect(contact['online'], isTrue);

      // A message sent through A reaches Ada's socket on B.
      final (status, _) = await send(
        a,
        'POST',
        '/api/v1/inbox/conversations/user/$ada/messages',
        json: {'body': 'Hello from A'},
        token: admin,
      );
      expect(status, 201);
      final message = await next(adaFrames, 'message');
      expect(message['data']['body'], 'Hello from A');

      // Deactivating her on A closes her socket on B.
      await send(
        a,
        'PATCH',
        '/api/v1/users/$ada',
        json: {'isActive': false},
        token: admin,
      );
      await next(adaFrames, 'deactivated');
      expect(
        await adaFrames.hasNext.timeout(const Duration(seconds: 5)),
        isFalse,
      );
      expect(adaSocket.closeCode, 4403);
      // Her (cached) token stops working on both servers at once.
      expect(
        (await send(b, 'GET', '/api/v1/auth/me', token: adaToken)).$1,
        401,
      );
    });

    test('a stopped server takes its accounts offline', () async {
      final (ada, adaToken) = await user('ada@test.io');
      final (_, adminFrames) = await socket(a, admin);
      await socket(b, adaToken);
      expect((await next(adminFrames, 'presence'))['data']['online'], isTrue);

      await appB.close();
      await infraB.close(); // says "bye"
      final offline = await next(adminFrames, 'presence');
      expect(offline['data']['account'], {'role': 'user', 'id': ada});
      expect(offline['data']['online'], isFalse);
      // Re-create B for tearDown.
      infraB = await connect().then((p) => p.$2);
      appB = buildApp(config, database: database, infra: infraB);
    });

    test('rate limits and caches are shared', () async {
      // Failed logins counted across servers: 3 on A + 2 on B, then locked.
      for (final base in [a, a, a, b, b]) {
        final (status, _) = await send(
          base,
          'POST',
          '/api/v1/auth/login',
          json: {'email': 'admin@test.io', 'password': 'wrong-pass'},
        );
        expect(status, 401);
      }
      final (status, body) = await send(
        a,
        'POST',
        '/api/v1/auth/login',
        json: {'email': 'admin@test.io', 'password': 'admin-pass-1'},
      );
      expect(status, 429);
      expect(body!['error']['details']['retryAfter'], greaterThan(0));

      // Dashboard cached on A, invalidated by a write on B.
      Future<int> total(Uri base) async {
        final (_, d) = await send(
          base,
          'GET',
          '/api/v1/dashboard',
          token: admin,
        );
        return d!['data']['tasks']['total'] as int;
      }

      expect(await total(a), 0);
      expect(await total(a), 0); // cached
      await send(
        b,
        'POST',
        '/api/v1/tasks',
        json: {'title': 'From B'},
        token: admin,
      );
      expect(await total(a), 1);
    });
  });

  scenario('in memory', () async {
    final broker = InMemoryBroker();
    final store = MemoryKeyValueStore();
    return (
      Infrastructure(store: store, bus: broker.connect()),
      Infrastructure(store: store, bus: broker.connect()),
    );
  });

  scenario('redis', () async {
    final redis =
        (AppConfig.load().redis.url == null
                ? const RedisConfig(url: RedisUrl(host: 'localhost'))
                : AppConfig.load().redis)
            .forTests();
    final RedisConnection probe;
    try {
      probe = await RedisConnection.open(redis.url!);
    } catch (_) {
      fail('Redis unreachable at ${redis.url}. Run `make db-up` first.');
    }
    await probe.flushDatabase();
    await probe.close();
    return (
      await Infrastructure.connect(redis),
      await Infrastructure.connect(redis),
    );
  });
}
