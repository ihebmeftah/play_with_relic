// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceDto _$DeviceDtoFromJson(Map<String, dynamic> json) => _DeviceDto(
  label: json['label'] as String,
  browser: json['browser'] as String?,
  os: json['os'] as String?,
  type: $enumDecode(_$DeviceTypeEnumMap, json['type']),
);

Map<String, dynamic> _$DeviceDtoToJson(_DeviceDto instance) =>
    <String, dynamic>{
      'label': instance.label,
      'browser': instance.browser,
      'os': instance.os,
      'type': _$DeviceTypeEnumMap[instance.type]!,
    };

const _$DeviceTypeEnumMap = {
  DeviceType.desktop: 'desktop',
  DeviceType.mobile: 'mobile',
  DeviceType.tablet: 'tablet',
  DeviceType.unknown: 'unknown',
};

_SessionResponseDto _$SessionResponseDtoFromJson(Map<String, dynamic> json) =>
    _SessionResponseDto(
      id: (json['id'] as num).toInt(),
      current: json['current'] as bool,
      online: json['online'] as bool,
      device: DeviceDto.fromJson(json['device'] as Map<String, dynamic>),
      ipAddress: json['ipAddress'] as String?,
      location: json['location'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastActiveAt: DateTime.parse(json['lastActiveAt'] as String),
    );

Map<String, dynamic> _$SessionResponseDtoToJson(_SessionResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'current': instance.current,
      'online': instance.online,
      'device': instance.device.toJson(),
      'ipAddress': instance.ipAddress,
      'location': instance.location,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastActiveAt': instance.lastActiveAt.toIso8601String(),
    };
