// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonHitDto _$PersonHitDtoFromJson(Map<String, dynamic> json) =>
    _PersonHitDto(
      person: PersonDto.fromJson(json['person'] as Map<String, dynamic>),
      canMessage: json['canMessage'] as bool,
    );

Map<String, dynamic> _$PersonHitDtoToJson(_PersonHitDto instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'canMessage': instance.canMessage,
    };

_SearchResponseDto _$SearchResponseDtoFromJson(Map<String, dynamic> json) =>
    _SearchResponseDto(
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => TaskResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      projects: (json['projects'] as List<dynamic>)
          .map((e) => ProjectSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      people: (json['people'] as List<dynamic>)
          .map((e) => PersonHitDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      meetings: (json['meetings'] as List<dynamic>)
          .map((e) => MeetingResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SearchResponseDtoToJson(_SearchResponseDto instance) =>
    <String, dynamic>{
      'tasks': instance.tasks.map((e) => e.toJson()).toList(),
      'projects': instance.projects.map((e) => e.toJson()).toList(),
      'people': instance.people.map((e) => e.toJson()).toList(),
      'meetings': instance.meetings.map((e) => e.toJson()).toList(),
    };
