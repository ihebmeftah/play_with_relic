import 'package:json_annotation/json_annotation.dart';

part 'health_status.g.dart';

enum HealthState {
  /// API up, database up.
  healthy,

  /// API answered 503: up, but the database is down.
  degraded,

  /// No answer at all (offline, server down, CORS).
  unreachable,
}

/// Body of `GET /health` (200, or `error.details` of a 503).
@JsonSerializable(createToJson: false)
class HealthStatus {
  const HealthStatus({
    required this.status,
    required this.database,
    this.uptimeSeconds,
  });

  factory HealthStatus.fromJson(Map<String, dynamic> json) =>
      _$HealthStatusFromJson(json);

  const HealthStatus.unreachable()
    : status = 'unreachable',
      database = 'unknown',
      uptimeSeconds = null;

  /// `ok` or `degraded` (from the API), or `unreachable` (client-side).
  final String status;

  /// `up`, `down`, or `unknown`.
  final String database;
  final int? uptimeSeconds;

  HealthState get state => switch (status) {
    'ok' when database == 'up' => HealthState.healthy,
    'unreachable' => HealthState.unreachable,
    _ => HealthState.degraded,
  };
}
