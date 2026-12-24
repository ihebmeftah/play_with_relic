// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonDto _$PersonDtoFromJson(Map<String, dynamic> json) => _PersonDto(
  role: $enumDecode(_$RoleEnumMap, json['role']),
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  avatarUrl: json['avatarUrl'] as String?,
);

Map<String, dynamic> _$PersonDtoToJson(_PersonDto instance) =>
    <String, dynamic>{
      'role': _$RoleEnumMap[instance.role]!,
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'avatarUrl': instance.avatarUrl,
    };

const _$RoleEnumMap = {Role.user: 'user', Role.admin: 'admin'};

_MeetingAttendeeDto _$MeetingAttendeeDtoFromJson(Map<String, dynamic> json) =>
    _MeetingAttendeeDto(
      person: PersonDto.fromJson(json['person'] as Map<String, dynamic>),
      required: json['required'] as bool,
    );

Map<String, dynamic> _$MeetingAttendeeDtoToJson(_MeetingAttendeeDto instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'required': instance.required,
    };

_MeetingProjectDto _$MeetingProjectDtoFromJson(Map<String, dynamic> json) =>
    _MeetingProjectDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$MeetingProjectDtoToJson(_MeetingProjectDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_MeetingResponseDto _$MeetingResponseDtoFromJson(Map<String, dynamic> json) =>
    _MeetingResponseDto(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String?,
      location: json['location'] as String?,
      startsAt: DateTime.parse(json['startsAt'] as String),
      endsAt: DateTime.parse(json['endsAt'] as String),
      project: json['project'] == null
          ? null
          : MeetingProjectDto.fromJson(json['project'] as Map<String, dynamic>),
      organizer: json['organizer'] == null
          ? null
          : PersonDto.fromJson(json['organizer'] as Map<String, dynamic>),
      attendees: (json['attendees'] as List<dynamic>)
          .map((e) => MeetingAttendeeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      canEdit: json['canEdit'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$MeetingResponseDtoToJson(_MeetingResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'location': instance.location,
      'startsAt': instance.startsAt.toIso8601String(),
      'endsAt': instance.endsAt.toIso8601String(),
      'project': instance.project?.toJson(),
      'organizer': instance.organizer?.toJson(),
      'attendees': instance.attendees.map((e) => e.toJson()).toList(),
      'canEdit': instance.canEdit,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
