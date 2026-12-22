// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionDevice _$SessionDeviceFromJson(Map<String, dynamic> json) =>
    SessionDevice(
      label: json['label'] as String,
      browser: json['browser'] as String?,
      os: json['os'] as String?,
      type:
          $enumDecodeNullable(
            _$DeviceTypeEnumMap,
            json['type'],
            unknownValue: DeviceType.unknown,
          ) ??
          DeviceType.unknown,
    );

const _$DeviceTypeEnumMap = {
  DeviceType.desktop: 'desktop',
  DeviceType.mobile: 'mobile',
  DeviceType.tablet: 'tablet',
  DeviceType.unknown: 'unknown',
};

Session _$SessionFromJson(Map<String, dynamic> json) => Session(
  id: (json['id'] as num).toInt(),
  device: SessionDevice.fromJson(json['device'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastActiveAt: DateTime.parse(json['lastActiveAt'] as String),
  current: json['current'] as bool? ?? false,
  online: json['online'] as bool? ?? false,
  ipAddress: json['ipAddress'] as String?,
  location: json['location'] as String?,
);

RevokedSessions _$RevokedSessionsFromJson(Map<String, dynamic> json) =>
    RevokedSessions(revoked: (json['revoked'] as num).toInt());
