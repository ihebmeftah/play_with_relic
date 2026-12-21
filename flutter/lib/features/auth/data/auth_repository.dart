import 'dart:async';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/token_refresher.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_requests.dart';
import '../models/auth_token.dart';
import '../models/user.dart';
import 'auth_api.dart';

/// Auth use cases over [AuthApi], [TokenStorage] and [TokenRefresher].
/// Throws only [ApiException].
class AuthRepository {
  AuthRepository(
    this._api,
    this._tokens,
    this._refresher, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final AuthApi _api;
  final TokenStorage _tokens;
  final TokenRefresher _refresher;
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

  /// Restores the session on startup by **refreshing** the saved tokens,
  /// so the user enters the app with a fresh access token (and the
  /// response carries the user, so no extra `/auth/me` call).
  ///
  /// Returns `null` when there is no valid session: nothing saved, a
  /// session from before refresh tokens, or the refresh is rejected
  /// (expired/revoked) — the tokens are then cleared. Throws [ApiException]
  /// for network/server errors, so a flaky connection doesn't log the
  /// user out.
  Future<User?> restoreSession() async {
    final tokens = await _tokens.read();
    if (tokens == null) return null;
    if (tokens.refreshToken == null) {
      await _tokens.clear();
      return null;
    }
    try {
      return AuthToken.fromJson(await _refresher.refresh()).user;
    } on DioException catch (e) {
      final error = ApiException.from(e);
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        await _tokens.clear();
        return null;
      }
      throw error;
    }
  }

  /// Signs out locally right away, and revokes the refresh token on the
  /// server in the background (best effort: offline is fine).
  Future<void> logout() async {
    final refreshToken = (await _tokens.read())?.refreshToken;
    await _tokens.clear();
    if (refreshToken != null) {
      unawaited(
        _api
            .logout(RefreshRequest(refreshToken: refreshToken))
            .catchError((Object _) {}),
      );
    }
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
