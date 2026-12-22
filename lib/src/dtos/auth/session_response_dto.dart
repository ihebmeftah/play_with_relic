import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/device.dart';
import '../../entities/session.dart';

part 'session_response_dto.freezed.dart';
part 'session_response_dto.g.dart';

/// What a session's user agent says about its device.
@freezed
abstract class DeviceDto with _$DeviceDto {
  const factory DeviceDto({
    /// "Chrome on macOS".
    required String label,
    String? browser,
    String? os,
    required DeviceType type,
  }) = _DeviceDto;

  factory DeviceDto.fromJson(Map<String, dynamic> json) =>
      _$DeviceDtoFromJson(json);

  factory DeviceDto.fromUserAgent(String? userAgent) {
    final d = DeviceInfo.fromUserAgent(userAgent);
    return DeviceDto(
      label: d.label,
      browser: d.browser,
      os: d.os,
      type: d.type,
    );
  }
}

/// Output DTO for `GET /api/v1/auth/sessions`: one signed-in device.
@freezed
abstract class SessionResponseDto with _$SessionResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory SessionResponseDto({
    required int id,

    /// The session making this request.
    required bool current,

    /// Has the realtime socket open right now.
    required bool online,
    required DeviceDto device,
    String? ipAddress,

    /// "Paris, France", "Local network", or `null` when unknown.
    String? location,
    required DateTime createdAt,
    required DateTime lastActiveAt,
  }) = _SessionResponseDto;

  factory SessionResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SessionResponseDtoFromJson(json);

  factory SessionResponseDto.fromEntity(
    Session session, {
    required bool current,
    required bool online,
  }) => SessionResponseDto(
    id: session.id,
    current: current,
    online: online,
    device: DeviceDto.fromUserAgent(session.userAgent),
    ipAddress: session.ipAddress,
    location: session.location,
    createdAt: session.createdAt.toUtc(),
    lastActiveAt: session.lastActiveAt.toUtc(),
  );
}
