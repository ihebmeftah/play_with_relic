import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/storage/token_storage.dart';
import 'package:taskflow/features/auth/data/auth_repository.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';

import '../support/fakes.dart';

DioException _status(int code) {
  final o = RequestOptions(path: '/api/v1/auth/me');
  return DioException.badResponse(
    statusCode: code,
    requestOptions: o,
    response: Response<Object?>(requestOptions: o, statusCode: code),
  );
}

void main() {
  final now = DateTime.utc(2026, 12, 21, 12);
  late FakeAuthApi api;
  late TokenStorage tokens;
  late AuthRepository repo;

  setUp(() {
    api = FakeAuthApi();
    tokens = memoryTokenStorage();
    repo = AuthRepository(api, tokens, clock: () => now);
  });

  test('login stores the token with its expiry', () async {
    api.onLogin = (_) async => ApiResponse(
      data: AuthToken(accessToken: 'jwt', expiresIn: 3600, user: testUser),
    );

    final user = await repo.login(
      const LoginRequest(email: 'ada@example.com', password: 'pw'),
    );

    expect(user.email, testUser.email);
    final stored = await tokens.read();
    expect(stored?.accessToken, 'jwt');
    expect(stored?.expiresAt, now.add(const Duration(hours: 1)));
    expect(stored?.refreshToken, isNull);
  });

  test('login failures surface as ApiException', () async {
    api.onLogin = (_) async => throw _status(401);
    await expectLater(
      repo.login(const LoginRequest(email: 'a@b.co', password: 'x')),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.unauthorized,
        ),
      ),
    );
    expect(await tokens.read(), isNull);
  });

  group('restoreSession', () {
    test('no token → null without calling the API', () async {
      expect(await repo.restoreSession(), isNull);
      expect(api.meCalls, 0);
    });

    test('expired token → cleared, null', () async {
      await tokens.save(
        StoredTokens(
          accessToken: 'old',
          expiresAt: now.subtract(const Duration(minutes: 1)),
        ),
      );
      expect(await repo.restoreSession(), isNull);
      expect(await tokens.read(), isNull);
      expect(api.meCalls, 0);
    });

    test('valid token → GET /auth/me', () async {
      await tokens.save(
        StoredTokens(
          accessToken: 'jwt',
          expiresAt: now.add(const Duration(hours: 1)),
        ),
      );
      api.onMe = () async => ApiResponse(data: testUser);
      expect((await repo.restoreSession())?.id, testUser.id);
    });

    test('token rejected (401) → cleared, null', () async {
      await tokens.save(
        StoredTokens(
          accessToken: 'jwt',
          expiresAt: now.add(const Duration(hours: 1)),
        ),
      );
      api.onMe = () async => throw _status(401);
      expect(await repo.restoreSession(), isNull);
      expect(await tokens.read(), isNull);
    });

    test('network error → rethrown, token kept', () async {
      await tokens.save(
        StoredTokens(
          accessToken: 'jwt',
          expiresAt: now.add(const Duration(hours: 1)),
        ),
      );
      api.onMe = () async => throw DioException.connectionError(
        requestOptions: RequestOptions(path: '/'),
        reason: 'offline',
      );
      await expectLater(repo.restoreSession(), throwsA(isA<ApiException>()));
      expect(await tokens.read(), isNotNull);
    });
  });

  test('logout clears tokens', () async {
    await tokens.save(
      StoredTokens(accessToken: 'jwt', expiresAt: now, refreshToken: 'r'),
    );
    await repo.logout();
    expect(await tokens.read(), isNull);
  });
}
