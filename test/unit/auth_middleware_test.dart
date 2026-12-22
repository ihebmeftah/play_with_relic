import 'dart:io';

import 'package:play_with_relic/src/core/http/json_response.dart';
import 'package:play_with_relic/src/core/security/token_service.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/admin.dart';
import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/middleware/authenticate.dart';
import 'package:play_with_relic/src/middleware/error_handler.dart';
import 'package:play_with_relic/src/middleware/require_role.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// No database: a tiny app with authenticate + requireRole in front of a
/// handler that echoes the caller's claims.
void main() {
  final tokens = JwtTokenService(
    secret: 'test-secret-test-secret-test-secret!',
    ttl: const Duration(minutes: 5),
  );
  String tokenFor(Role role) => tokens.issue(switch (role) {
    Role.admin => AdminAccount(
      Admin(id: 1, name: 'X', email: 'x@x.io', createdAt: DateTime(2026)),
    ),
    Role.user => UserAccount(
      User(
        id: 1,
        name: 'X',
        email: 'x@x.io',
        adminId: 1,
        createdAt: DateTime(2026),
      ),
    ),
  }, sessionId: 1).token;

  late RelicApp app;
  late Uri base;
  final client = HttpClient();

  setUp(() async {
    final router = RelicRouter()
      ..any('/items', (req) => JsonResponse.ok({'role': req.auth.role.name}));
    app = RelicApp()
      ..use('/', errorHandler())
      ..use('/', authenticate(tokens))
      ..use('/', requireRole(Role.admin, only: writeMethods))
      ..any('/**', router.asHandler);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  });

  tearDown(() => app.close());
  tearDownAll(() => client.close(force: true));

  Future<int> send(String method, {String? authorization}) async {
    final req = await client.openUrl(method, base.resolve('/items'));
    if (authorization != null) req.headers.set('authorization', authorization);
    final res = await req.close();
    await res.drain<void>();
    return res.statusCode;
  }

  test('401 without a token or with a bad one', () async {
    expect(await send('GET'), 401);
    expect(await send('GET', authorization: 'Basic abc'), 401);
    expect(await send('GET', authorization: 'Bearer nope'), 401);
  });

  test('any valid token can read', () async {
    expect(
      await send('GET', authorization: 'Bearer ${tokenFor(Role.user)}'),
      200,
    );
    expect(
      await send('GET', authorization: 'bearer ${tokenFor(Role.user)}'),
      200,
    );
  });

  test('writes need the admin role (403 for user)', () async {
    expect(
      await send('POST', authorization: 'Bearer ${tokenFor(Role.user)}'),
      403,
    );
    expect(
      await send('DELETE', authorization: 'Bearer ${tokenFor(Role.admin)}'),
      200,
    );
  });
}
