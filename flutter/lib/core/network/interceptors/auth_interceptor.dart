import 'package:dio/dio.dart';

import '../../storage/token_storage.dart';
import '../auth_events.dart';
import '../token_refresher.dart';

/// Adds the bearer token, and recovers from an expired one:
///
/// 1. An authenticated request gets **401** (e.g. `Token expired`).
/// 2. Refresh the tokens once ([TokenRefresher], shared with startup).
/// 3. Retry the request with the new access token.
/// 4. If the refresh is rejected (or the retry is 401 again), emit
///    [AuthEvent.sessionExpired]: the session logs out.
///
/// `extra` key: set [authKey] to `false` on a request that must not carry
/// the token (login, register, health). Retrofit:
/// `@Extra({AuthInterceptor.authKey: false})`.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._events, this._refresher);

  static const authKey = 'auth';

  /// Marks a request already retried after a refresh (no second attempt).
  static const _retriedKey = 'auth.retried';

  final TokenStorage _tokens;
  final AuthEventBus _events;
  final TokenRefresher _refresher;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[authKey] != false) {
      final tokens = await _tokens.read();
      // Sent even if it looks expired locally: the server decides, and a
      // 401 is recovered below by refreshing.
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final sentToken = request.headers.containsKey('Authorization');
    if (err.response?.statusCode != 401 ||
        !sentToken ||
        request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    // Several requests can fail with the same expired token. Errors are
    // queued, so by the time a later one gets here an earlier one may have
    // refreshed already: then just retry with the newer token.
    final current = await _tokens.read();
    final sent = request.headers['Authorization'];
    if (current != null && sent != 'Bearer ${current.accessToken}') {
      return _retry(request, current.accessToken, err, handler);
    }

    if (!await _refresher.canRefresh()) {
      _events.emit(AuthEvent.sessionExpired);
      return handler.next(err);
    }

    final String accessToken;
    try {
      accessToken = (await _refresher.refresh())['accessToken'] as String;
    } on DioException catch (refreshError) {
      // A response (401 invalid/expired/revoked) means the session is over;
      // no response (offline) means try again later, keep the session.
      if (refreshError.response != null) {
        _events.emit(AuthEvent.sessionExpired);
      }
      return handler.next(err);
    }
    return _retry(request, accessToken, err, handler);
  }

  Future<void> _retry(
    RequestOptions request,
    String accessToken,
    DioException original,
    ErrorInterceptorHandler handler,
  ) async {
    // An upload's body was consumed by the first attempt.
    if (request.data case final FormData form) request.data = form.clone();
    try {
      final retried = await _refresher.dio.fetch<Object?>(
        request
          ..headers['Authorization'] = 'Bearer $accessToken'
          ..extra[_retriedKey] = true,
      );
      handler.resolve(retried);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        _events.emit(AuthEvent.sessionExpired);
      }
      handler.next(retryError);
    }
  }
}
