import 'package:dio/dio.dart';

import '../../storage/token_storage.dart';
import '../auth_events.dart';

/// `extra` key: set to `false` on a request that must not carry the token
/// (login, health). Retrofit: `@Extra({AuthInterceptor.authKey: false})`.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._events);

  static const authKey = 'auth';

  final TokenStorage _tokens;
  final AuthEventBus _events;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[authKey] != false) {
      final tokens = await _tokens.read();
      if (tokens != null && !tokens.isExpired()) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sentToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && sentToken) {
      // No refresh endpoint exists yet, so a rejected token ends the
      // session. With refresh tokens, refresh and retry here instead.
      _events.emit(AuthEvent.sessionExpired);
    }
    handler.next(err);
  }
}
