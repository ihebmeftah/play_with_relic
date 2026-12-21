import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:logger/logger.dart';

import '../config/app_env.dart';
import '../storage/token_storage.dart';
import 'auth_events.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Builds the shared [Dio] client used by every Retrofit API.
Dio createDio({
  required AppEnv env,
  required TokenStorage tokens,
  required AuthEventBus events,
  required Logger logger,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: env.connectTimeout,
      receiveTimeout: env.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(AuthInterceptor(tokens, events));
  if (env.enableHttpLogs && !kReleaseMode) {
    dio.interceptors.add(LoggingInterceptor(logger));
  }
  return dio;
}
