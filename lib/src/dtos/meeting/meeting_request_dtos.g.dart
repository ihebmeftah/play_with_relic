// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_request_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendeeDto _$AttendeeDtoFromJson(Map<String, dynamic> json) => _AttendeeDto(
  role: $enumDecode(_$RoleEnumMap, json['role']),
  id: (json['id'] as num).toInt(),
  required: json['required'] as bool? ?? true,
);

Map<String, dynamic> _$AttendeeDtoToJson(_AttendeeDto instance) =>
    <String, dynamic>{
      'role': _$RoleEnumMap[instance.role]!,
      'id': instance.id,
      'required': instance.required,
    };

const _$RoleEnumMap = {Role.user: 'user', Role.admin: 'admin'};

_CreateMeetingDto _$CreateMeetingDtoFromJson(Map<String, dynamic> json) =>
    _CreateMeetingDto(
      title: json['title'] as String,
      description: json['description'] as String?,
      location: json['location'] as String?,
      startsAt: json['startsAt'] as String,
      endsAt: json['endsAt'] as String,
      projectId: (json['projectId'] as num?)?.toInt(),
      attendees:
          (json['attendees'] as List<dynamic>?)
              ?.map((e) => AttendeeDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AttendeeDto>[],
    );

Map<String, dynamic> _$CreateMeetingDtoToJson(_CreateMeetingDto instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'location': instance.location,
      'startsAt': instance.startsAt,
      'endsAt': instance.endsAt,
      'projectId': instance.projectId,
      'attendees': instance.attendees.map((e) => e.toJson()).toList(),
    };

_UpdateMeetingDto _$UpdateMeetingDtoFromJson(Map<String, dynamic> json) =>
    _UpdateMeetingDto(
      title: json['title'] as String?,
      description: json['description'] as String?,
      location: json['location'] as String?,
      startsAt: json['startsAt'] as String?,
      endsAt: json['endsAt'] as String?,
      projectId: (json['projectId'] as num?)?.toInt(),
      attendees: (json['attendees'] as List<dynamic>?)
          ?.map((e) => AttendeeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$UpdateMeetingDtoToJson(_UpdateMeetingDto instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'location': instance.location,
      'startsAt': instance.startsAt,
      'endsAt': instance.endsAt,
      'projectId': instance.projectId,
      'attendees': instance.attendees?.map((e) => e.toJson()).toList(),
    };
