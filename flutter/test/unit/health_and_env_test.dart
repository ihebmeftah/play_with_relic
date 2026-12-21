import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/config/app_env.dart';
import 'package:taskflow/features/health/data/health_api.dart';
import 'package:taskflow/features/health/data/health_repository.dart';
import 'package:taskflow/features/health/models/health_status.dart';
import 'package:taskflow/features/home/views/widgets/system_status_card.dart';

class _Api implements HealthApi {
  _Api(this.result);
  final Future<HealthStatus> Function() result;
  @override
  Future<HealthStatus> check() => result();
}

void main() {
  group('HealthRepository', () {
    test('200 → healthy', () async {
      final repo = HealthRepository(
        _Api(
          () async => const HealthStatus(
            status: 'ok',
            database: 'up',
            uptimeSeconds: 5,
          ),
        ),
      );
      expect((await repo.check()).state, HealthState.healthy);
    });

    test('503 → degraded, read from error.details', () async {
      final o = RequestOptions(path: '/health');
      final repo = HealthRepository(
        _Api(
          () async => throw DioException.badResponse(
            statusCode: 503,
            requestOptions: o,
            response: Response<Object?>(
              requestOptions: o,
              statusCode: 503,
              data: {
                'error': {
                  'status': 503,
                  'message': 'Database unavailable',
                  'details': {
                    'status': 'degraded',
                    'database': 'down',
                    'uptimeSeconds': 9,
                  },
                },
              },
            ),
          ),
        ),
      );
      final status = await repo.check();
      expect(status.state, HealthState.degraded);
      expect(status.database, 'down');
      expect(status.uptimeSeconds, 9);
    });

    test('no response → unreachable (never throws)', () async {
      final repo = HealthRepository(
        _Api(
          () async => throw DioException.connectionError(
            requestOptions: RequestOptions(path: '/health'),
            reason: 'down',
          ),
        ),
      );
      expect((await repo.check()).state, HealthState.unreachable);
    });
  });

  group('AppEnv.normalizeBaseUrl', () {
    test('strips trailing slashes', () {
      expect(
        AppEnv.normalizeBaseUrl('http://127.0.0.1:8080//'),
        'http://127.0.0.1:8080',
      );
    });

    test('rejects non-http URLs', () {
      expect(
        () => AppEnv.normalizeBaseUrl('localhost:8080'),
        throwsFormatException,
      );
      expect(
        () => AppEnv.normalizeBaseUrl('ftp://x.io'),
        throwsFormatException,
      );
      expect(() => AppEnv.normalizeBaseUrl(''), throwsFormatException);
    });

    test('environment parsing falls back to development', () {
      expect(AppEnvironment.parse('PRODUCTION'), AppEnvironment.production);
      expect(AppEnvironment.parse('nope'), AppEnvironment.development);
    });
  });

  test('formatUptime', () {
    expect(formatUptime(42), '42s');
    expect(formatUptime(3600), '1h');
    expect(formatUptime(93784), '1d 2h 3m');
  });
}
