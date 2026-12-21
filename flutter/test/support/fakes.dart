import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/network/token_refresher.dart';
import 'package:taskflow/core/storage/token_storage.dart';
import 'package:taskflow/features/auth/data/auth_api.dart';
import 'package:taskflow/features/auth/data/auth_repository.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/health/data/health_api.dart';
import 'package:taskflow/features/health/data/health_repository.dart';
import 'package:taskflow/features/health/models/health_status.dart';

final testUser = User(
  id: 1,
  name: 'Ada Lovelace',
  email: 'ada@example.com',
  role: UserRole.admin,
  createdAt: DateTime.utc(2026, 1, 15),
);

/// [TokenStorage] over the plugin's in-memory mock.
TokenStorage memoryTokenStorage([Map<String, String> initial = const {}]) {
  FlutterSecureStorage.setMockInitialValues(Map.of(initial));
  return TokenStorage(const FlutterSecureStorage());
}

/// Scriptable [AuthApi]: set the `on*` handlers per test.
class FakeAuthApi implements AuthApi {
  Future<ApiResponse<AuthToken>> Function(LoginRequest body)? onLogin;
  Future<ApiResponse<AuthToken>> Function(RegisterRequest body)? onRegister;
  Future<ApiResponse<User>> Function()? onMe;

  int meCalls = 0;
  final logoutCalls = <String>[];

  @override
  Future<ApiResponse<AuthToken>> login(LoginRequest body) => onLogin!(body);

  @override
  Future<ApiResponse<AuthToken>> register(RegisterRequest body) =>
      onRegister!(body);

  @override
  Future<void> logout(RefreshRequest body) async =>
      logoutCalls.add(body.refreshToken);

  @override
  Future<ApiResponse<User>> me() {
    meCalls++;
    return onMe!();
  }
}

/// Scriptable [TokenRefresher]: [onRefresh] returns the AuthToken JSON
/// (`data`) or throws a [DioException]. No HTTP, no storage writes.
class FakeTokenRefresher extends TokenRefresher {
  FakeTokenRefresher([TokenStorage? tokens])
    : super(Dio(), tokens ?? memoryTokenStorage());

  Future<Map<String, dynamic>> Function()? onRefresh;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> refresh() {
    calls++;
    return onRefresh!();
  }
}

/// `data` of a successful login/refresh, as JSON.
Map<String, dynamic> authTokenJson({
  String accessToken = 'new-access',
  String refreshToken = 'new-refresh',
}) => {
  'accessToken': accessToken,
  'tokenType': 'Bearer',
  'expiresIn': 900,
  'refreshToken': refreshToken,
  'refreshExpiresIn': 2592000,
  'user': testUser.toJson(),
};

/// [AuthRepository] with canned results, for controller/widget tests.
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.restored, this.restoreError})
    : super(FakeAuthApi(), memoryTokenStorage(), FakeTokenRefresher());

  User? restored;
  Object? restoreError;

  /// What `login` does; defaults to success with [testUser].
  Future<User> Function(LoginRequest)? onLogin;
  Future<User> Function(RegisterRequest)? onRegister;

  final loginCalls = <LoginRequest>[];
  final registerCalls = <RegisterRequest>[];
  bool loggedOut = false;

  @override
  Future<User?> restoreSession() async {
    if (restoreError != null) throw restoreError!;
    return restored;
  }

  @override
  Future<User> login(LoginRequest request) async {
    loginCalls.add(request);
    return onLogin?.call(request) ?? testUser;
  }

  @override
  Future<User> register(RegisterRequest request) async {
    registerCalls.add(request);
    return onRegister?.call(request) ?? testUser;
  }

  @override
  Future<User> me() async => restored ?? testUser;

  @override
  Future<void> logout() async => loggedOut = true;
}

class FakeHealthRepository extends HealthRepository {
  FakeHealthRepository([
    this.status = const HealthStatus(
      status: 'ok',
      database: 'up',
      uptimeSeconds: 42,
    ),
  ]) : super(_UnusedHealthApi());

  HealthStatus status;

  @override
  Future<HealthStatus> check() async => status;
}

class _UnusedHealthApi implements HealthApi {
  @override
  Future<HealthStatus> check() => throw UnimplementedError();
}

const invalidCredentials = ApiException(
  kind: ApiErrorKind.unauthorized,
  statusCode: 401,
  message: 'Invalid email or password',
);
