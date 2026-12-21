import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// Calls `POST /api/v1/auth/refresh` and saves the new token pair.
///
/// The API rotates refresh tokens (each works once), so two refreshes with
/// the same token would make the second fail and log the user out. All
/// callers (the [AuthInterceptor] on a 401, session restore on startup)
/// therefore share one in-flight call.
///
/// Uses its own [Dio] **without** the auth interceptor, so a failing
/// refresh can't trigger another refresh.
class TokenRefresher {
  TokenRefresher(this._dio, this._tokens, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const path = '/api/v1/auth/refresh';

  final Dio _dio;
  final TokenStorage _tokens;
  final DateTime Function() _now;

  Future<Map<String, dynamic>>? _inFlight;

  /// The bare client, also used to retry a request after a refresh.
  Dio get dio => _dio;

  /// Whether a refresh token is saved (sessions from before refresh tokens
  /// existed have none).
  Future<bool> canRefresh() async =>
      (await _tokens.read(reload: true))?.refreshToken != null;

  /// Refreshes and saves the tokens; returns the response `data` (the
  /// AuthToken JSON, including `user`).
  ///
  /// Throws the [DioException] of the call: with a response (401, 422…)
  /// the session is over; without one (offline) it may still be valid.
  /// Throws [StateError] if no refresh token is saved.
  Future<Map<String, dynamic>> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<Map<String, dynamic>> _refresh() async {
    final refreshToken = (await _tokens.read(reload: true))?.refreshToken;
    if (refreshToken == null) throw StateError('No refresh token saved');

    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: {'refreshToken': refreshToken},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    await _tokens.save(
      StoredTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        expiresAt: _now().add(Duration(seconds: data['expiresIn'] as int)),
      ),
    );
    return data;
  }
}
