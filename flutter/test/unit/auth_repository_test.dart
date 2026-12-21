import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/storage/token_storage.dart';
import 'package:taskflow/features/auth/data/auth_repository.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';

import '../support/fakes.dart';

DioException _status(int code, [String path = '/api/v1/auth/me']) {
  final o = RequestOptions(path: path);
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
  late FakeTokenRefresher refresher;
  late AuthRepository repo;

  setUp(() {
    api = FakeAuthApi();
    tokens = memoryTokenStorage();
    refresher = FakeTokenRefresher(tokens);
    repo = AuthRepository(api, tokens, refresher, clock: () => now);
  });

  Future<void> saveSession({String? refreshToken = 'r1'}) => tokens.save(
    StoredTokens(
      accessToken: 'jwt',
      expiresAt: now.subtract(const Duration(minutes: 1)), // expired
      refreshToken: refreshToken,
    ),
  );

  test('login stores both tokens and the access expiry', () async {
    api.onLogin = (_) async => ApiResponse(
      data: AuthToken(
        accessToken: 'jwt',
        expiresIn: 3600,
        refreshToken: 'r1',
        user: testUser,
      ),
    );

    final user = await repo.login(
      const LoginRequest(email: 'ada@example.com', password: 'pw'),
    );

    expect(user.email, testUser.email);
    final stored = await tokens.read();
    expect(stored?.accessToken, 'jwt');
    expect(stored?.expiresAt, now.add(const Duration(hours: 1)));
    expect(stored?.refreshToken, 'r1');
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

  group('restoreSession (refreshes on app start)', () {
    test('nothing saved → null, no refresh', () async {
      expect(await repo.restoreSession(), isNull);
      expect(refresher.calls, 0);
    });

    test('saved session → refresh, even if the access token expired', () async {
      await saveSession();
      refresher.onRefresh = () async => authTokenJson();
      expect((await repo.restoreSession())?.id, testUser.id);
      expect(refresher.calls, 1);
      expect(api.meCalls, 0); // the refresh response carries the user
    });

    test('refresh rejected (401) → cleared, null', () async {
      await saveSession();
      refresher.onRefresh = () async =>
          throw _status(401, '/api/v1/auth/refresh');
      expect(await repo.restoreSession(), isNull);
      expect(await tokens.read(), isNull);
    });

    test('network error → rethrown, session kept', () async {
      await saveSession();
      refresher.onRefresh = () async => throw DioException.connectionError(
        requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
        reason: 'offline',
      );
      await expectLater(repo.restoreSession(), throwsA(isA<ApiException>()));
      expect(await tokens.read(), isNotNull);
    });

    test('server error (500) → rethrown, session kept', () async {
      await saveSession();
      refresher.onRefresh = () async =>
          throw _status(500, '/api/v1/auth/refresh');
      await expectLater(repo.restoreSession(), throwsA(isA<ApiException>()));
      expect(await tokens.read(), isNotNull);
    });

    test('old session without refresh token → cleared, null', () async {
      await saveSession(refreshToken: null);
      expect(await repo.restoreSession(), isNull);
      expect(await tokens.read(), isNull);
      expect(refresher.calls, 0);
    });
  });

  test('logout clears tokens and revokes the refresh token', () async {
    await saveSession();
    await repo.logout();
    expect(await tokens.read(), isNull);
    await Future<void>.delayed(Duration.zero);
    expect(api.logoutCalls, ['r1']);
  });
}
