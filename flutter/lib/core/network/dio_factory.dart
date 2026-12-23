import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:logger/logger.dart';

import '../config/app_env.dart';
import '../storage/token_storage.dart';
import 'auth_events.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'token_refresher.dart';

/// Longest a file upload or download may take.
const transferTimeout = Duration(minutes: 5);

/// Builds the shared [Dio] client used by every Retrofit API. [transfers]
/// = the one for file uploads and downloads: on web the timeouts cap the
/// whole request, so the normal ones would cut big files off.
Dio createDio({
  required AppEnv env,
  required TokenStorage tokens,
  required AuthEventBus events,
  required TokenRefresher refresher,
  required Logger logger,
  bool transfers = false,
}) {
  final dio = createBareDio(env: env, logger: logger);
  if (transfers) {
    dio.options
      ..connectTimeout = transferTimeout
      ..receiveTimeout = transferTimeout;
  }
  // Auth first, so it sees the request before logging and errors after.
  dio.interceptors.insert(0, AuthInterceptor(tokens, events, refresher));
  return dio;
}

/// Same configuration without the auth interceptor: used by
/// [TokenRefresher] for the refresh call and for retries.
Dio createBareDio({required AppEnv env, required Logger logger}) {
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

  if (env.enableHttpLogs && !kReleaseMode) {
    dio.interceptors.add(LoggingInterceptor(logger));
  }
  return dio;
}
