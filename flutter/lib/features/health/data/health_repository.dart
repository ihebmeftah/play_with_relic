import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../models/health_status.dart';
import 'health_api.dart';

class HealthRepository {
  HealthRepository(this._api);

  final HealthApi _api;

  /// Never throws: a failed check is a [HealthStatus] too, so the UI can
  /// show the server's state without error handling.
  Future<HealthStatus> check() async {
    try {
      return await _api.check();
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      final details = error.details;
      // 503 carries the same body under error.details.
      if (error.statusCode == 503 && details is Map<String, dynamic>) {
        return HealthStatus.fromJson(details);
      }
      if (error.isNetwork) return const HealthStatus.unreachable();
      return const HealthStatus(
        status: 'degraded',
        database: 'unknown',
        uptimeSeconds: null,
      );
    }
  }
}
