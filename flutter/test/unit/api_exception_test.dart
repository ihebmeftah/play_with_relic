import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';

DioException _bad(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

void main() {
  test('parses the API error envelope', () {
    final e = ApiException.fromDio(
      _bad(401, {
        'error': {'status': 401, 'message': 'Invalid email or password'},
      }),
    );
    expect(e.kind, ApiErrorKind.unauthorized);
    expect(e.statusCode, 401);
    expect(e.message, 'Invalid email or password');
  });

  test('422 details become field errors', () {
    final e = ApiException.fromDio(
      _bad(422, {
        'error': {
          'status': 422,
          'message': 'Validation failed',
          'details': {'password': 'Too short', 'email': 'Invalid'},
        },
      }),
    );
    expect(e.kind, ApiErrorKind.validation);
    expect(e.fieldErrors, {'password': 'Too short', 'email': 'Invalid'});
  });

  test('field errors only for 422', () {
    final e = ApiException.fromResponse(503, {
      'error': {
        'message': 'Database unavailable',
        'details': {'status': 'degraded'},
      },
    });
    expect(e.kind, ApiErrorKind.server);
    expect(e.fieldErrors, isEmpty);
    expect(e.details, {'status': 'degraded'});
  });

  test('unknown body shape falls back to a generic message', () {
    final e = ApiException.fromResponse(409, 'not json');
    expect(e.kind, ApiErrorKind.conflict);
    expect(e.message, isNotEmpty);
  });

  test('connection errors and timeouts are network errors', () {
    final options = RequestOptions(path: '/x');
    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      final e = ApiException.fromDio(
        DioException(requestOptions: options, type: type),
      );
      expect(e.kind, ApiErrorKind.network, reason: '$type');
    }
    // Web: CORS failures / server down arrive as `unknown` with no response.
    expect(
      ApiException.fromDio(DioException(requestOptions: options)).kind,
      ApiErrorKind.network,
    );
  });

  test('from() wraps arbitrary errors', () {
    expect(ApiException.from(StateError('x')).kind, ApiErrorKind.unknown);
    const original = ApiException(kind: ApiErrorKind.forbidden, message: 'm');
    expect(identical(ApiException.from(original), original), isTrue);
  });
}
