import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_requests.dart';
import '../models/auth_token.dart';
import '../models/user.dart';
import 'auth_api.dart';

/// Auth use cases over [AuthApi] and [TokenStorage].
/// Throws only [ApiException].
class AuthRepository {
  AuthRepository(this._api, this._tokens, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AuthApi _api;
  final TokenStorage _tokens;
  final DateTime Function() _now;

  /// Logs in and persists the tokens.
  Future<User> login(LoginRequest request) =>
      _guard(() async => _persist((await _api.login(request)).data));

  /// Creates an account and signs in with the returned token.
  Future<User> register(RegisterRequest request) =>
      _guard(() async => _persist((await _api.register(request)).data));

  Future<User> _persist(AuthToken token) async {
    await _tokens.save(
      StoredTokens(
        accessToken: token.accessToken,
        refreshToken: token.refreshToken,
        expiresAt: _now().add(Duration(seconds: token.expiresIn)),
      ),
    );
    return token.user;
  }

  Future<User> me() => _guard(() async => (await _api.me()).data);

  /// Restores the session from storage on startup.
  ///
  /// Returns `null` when there is no valid session (no token, expired, or
  /// rejected by the API). Throws [ApiException] for network/server errors,
  /// so a flaky connection doesn't log the user out.
  Future<User?> restoreSession() async {
    final tokens = await _tokens.read();
    if (tokens == null) return null;
    if (tokens.isExpired(_now())) {
      await _tokens.clear();
      return null;
    }
    try {
      return await me();
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        await _tokens.clear();
        return null;
      }
      rethrow;
    }
  }

  Future<void> logout() => _tokens.clear();

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
