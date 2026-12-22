import 'package:json_annotation/json_annotation.dart';

part 'session.g.dart';

/// Kind of device a session was opened from (parsed from its User-Agent).
@JsonEnum()
enum DeviceType {
  desktop,
  mobile,
  tablet,
  @JsonValue('unknown')
  unknown,
}

/// What the server could tell about a session's device.
@JsonSerializable(createToJson: false)
class SessionDevice {
  const SessionDevice({
    required this.label,
    this.browser,
    this.os,
    this.type = DeviceType.unknown,
  });

  factory SessionDevice.fromJson(Map<String, dynamic> json) =>
      _$SessionDeviceFromJson(json);

  /// e.g. "Chrome on macOS".
  final String label;
  final String? browser;
  final String? os;

  @JsonKey(unknownEnumValue: DeviceType.unknown)
  final DeviceType type;
}

/// One signed-in device of the current account (`GET /auth/sessions`).
@JsonSerializable(createToJson: false)
class Session {
  const Session({
    required this.id,
    required this.device,
    required this.createdAt,
    required this.lastActiveAt,
    this.current = false,
    this.online = false,
    this.ipAddress,
    this.location,
  });

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);

  final int id;

  /// The session this app is using.
  @JsonKey(defaultValue: false)
  final bool current;

  /// The realtime socket of this session is open right now.
  @JsonKey(defaultValue: false)
  final bool online;
  final SessionDevice device;
  final String? ipAddress;

  /// e.g. "Paris, France" or "Local network"; `null` = unknown.
  final String? location;
  final DateTime createdAt;
  final DateTime lastActiveAt;
}

/// `{revoked}` of `DELETE /auth/sessions`.
@JsonSerializable(createToJson: false)
class RevokedSessions {
  const RevokedSessions({required this.revoked});

  factory RevokedSessions.fromJson(Map<String, dynamic> json) =>
      _$RevokedSessionsFromJson(json);

  final int revoked;
}
