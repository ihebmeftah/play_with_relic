import 'package:relic/relic.dart';

import '../core/http/json_response.dart';

class HealthController {
  HealthController({required this._pingDatabase}) : _startedAt = DateTime.now();

  final Future<bool> Function() _pingDatabase;
  final DateTime _startedAt;

  /// GET /health — 200 when the database answers, 503 otherwise.
  Future<Response> check(Request req) async {
    final dbUp = await _pingDatabase();
    final body = {
      'status': dbUp ? 'ok' : 'degraded',
      'database': dbUp ? 'up' : 'down',
      'uptimeSeconds': DateTime.now().difference(_startedAt).inSeconds,
    };
    return dbUp
        ? JsonResponse.ok(body)
        : JsonResponse.error(503, 'Database unavailable', details: body);
  }
}
