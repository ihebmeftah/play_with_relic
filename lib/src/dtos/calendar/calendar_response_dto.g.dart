// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CalendarResponseDto _$CalendarResponseDtoFromJson(Map<String, dynamic> json) =>
    _CalendarResponseDto(
      projects: (json['projects'] as List<dynamic>)
          .map((e) => ProjectSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => TaskResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      meetings: (json['meetings'] as List<dynamic>)
          .map((e) => MeetingResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CalendarResponseDtoToJson(
  _CalendarResponseDto instance,
) => <String, dynamic>{
  'projects': instance.projects.map((e) => e.toJson()).toList(),
  'tasks': instance.tasks.map((e) => e.toJson()).toList(),
  'meetings': instance.meetings.map((e) => e.toJson()).toList(),
};
