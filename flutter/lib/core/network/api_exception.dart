import 'package:dio/dio.dart';

/// What went wrong, independent of HTTP details. Views switch on this to
/// pick a message or a recovery (retry, re-login, fix the form).
enum ApiErrorKind {
  /// No response: offline, DNS, CORS, server down, timeout.
  network,
  unauthorized,
  forbidden,
  notFound,
  conflict,

  /// 422 with per-field messages in [ApiException.fieldErrors].
  validation,
  badRequest,
  server,
  cancelled,
  unknown,
}

/// The single error type repositories throw. Built from a [DioException]
/// and the API error envelope `{"error": {status, message, details?}}`.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.details,
  });

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: 'The server took too long to respond. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          kind: ApiErrorKind.network,
          message:
              "Can't reach the server. Check your connection and try again.",
        );
      case DioExceptionType.cancel:
        return const ApiException(
          kind: ApiErrorKind.cancelled,
          message: 'Request cancelled.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: 'Secure connection failed.',
        );
      case DioExceptionType.badResponse:
        return ApiException.fromResponse(
          e.response?.statusCode,
          e.response?.data,
        );
      case DioExceptionType.unknown:
        // On web, a CORS rejection or a server that is down surfaces here
        // with no response.
        if (e.response == null) {
          return const ApiException(
            kind: ApiErrorKind.network,
            message:
                "Can't reach the server. Check your connection and try again.",
          );
        }
        return ApiException.fromResponse(
          e.response?.statusCode,
          e.response?.data,
        );
    }
  }

  /// Parses the error envelope. Unknown shapes fall back to a generic
  /// message for the status code.
  factory ApiException.fromResponse(int? status, Object? body) {
    String? message;
    Object? details;
    if (body is Map && body['error'] is Map) {
      final error = body['error'] as Map;
      message = error['message'] as String?;
      details = error['details'];
    }

    final kind = switch (status) {
      400 => ApiErrorKind.badRequest,
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      422 => ApiErrorKind.validation,
      final s? when s >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };

    final fieldErrors = <String, String>{
      if (kind == ApiErrorKind.validation && details is Map)
        for (final entry in details.entries)
          if (entry.value is String) '${entry.key}': entry.value as String,
    };

    return ApiException(
      kind: kind,
      statusCode: status,
      message: message ?? _fallbackMessage(kind),
      fieldErrors: fieldErrors,
      details: details,
    );
  }

  /// Wraps anything thrown into an [ApiException] so callers handle one type.
  factory ApiException.from(Object error) => switch (error) {
    ApiException() => error,
    DioException() => ApiException.fromDio(error),
    _ => ApiException(
      kind: ApiErrorKind.unknown,
      message: _fallbackMessage(ApiErrorKind.unknown),
      details: error,
    ),
  };

  final ApiErrorKind kind;

  /// Human-readable, safe to show to the user.
  final String message;
  final int? statusCode;

  /// Field → message, for 422 responses. Keys match request JSON keys.
  final Map<String, String> fieldErrors;
  final Object? details;

  bool get isNetwork => kind == ApiErrorKind.network;

  static String _fallbackMessage(ApiErrorKind kind) => switch (kind) {
    ApiErrorKind.network => "Can't reach the server.",
    ApiErrorKind.unauthorized => 'Your session has expired. Sign in again.',
    ApiErrorKind.forbidden => "You don't have permission to do that.",
    ApiErrorKind.notFound => "We couldn't find what you were looking for.",
    ApiErrorKind.conflict => 'That conflicts with existing data.',
    ApiErrorKind.validation => 'Some fields need your attention.',
    ApiErrorKind.badRequest => 'The request was invalid.',
    ApiErrorKind.server => 'Something went wrong on our side. Try again.',
    ApiErrorKind.cancelled => 'Request cancelled.',
    ApiErrorKind.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => 'ApiException($kind, $statusCode): $message';
}
