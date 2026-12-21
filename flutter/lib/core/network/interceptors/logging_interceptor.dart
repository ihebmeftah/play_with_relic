import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Logs one line per request: method, path, status, duration.
/// Never logs headers or bodies (they carry tokens and passwords).
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._log);

  final Logger _log;
  static const _startKey = '_startedAt';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log.d(_line(response.requestOptions, response.statusCode));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.w(
      '${_line(err.requestOptions, err.response?.statusCode)} ${err.type.name}',
    );
    handler.next(err);
  }

  String _line(RequestOptions o, int? status) {
    final started = o.extra[_startKey];
    final ms = started is DateTime
        ? DateTime.now().difference(started).inMilliseconds
        : null;
    return '${o.method} ${o.path} → ${status ?? '—'}${ms == null ? '' : ' (${ms}ms)'}';
  }
}
