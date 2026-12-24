// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_summary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProjectSummaryDto _$ProjectSummaryDtoFromJson(Map<String, dynamic> json) =>
    _ProjectSummaryDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      status: $enumDecode(_$ProjectStatusEnumMap, json['status']),
      priority: $enumDecode(_$ProjectPriorityEnumMap, json['priority']),
      startDate: json['startDate'] as String?,
      dueDate: json['dueDate'] as String?,
    );

Map<String, dynamic> _$ProjectSummaryDtoToJson(_ProjectSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': _$ProjectStatusEnumMap[instance.status]!,
      'priority': _$ProjectPriorityEnumMap[instance.priority]!,
      'startDate': instance.startDate,
      'dueDate': instance.dueDate,
    };

const _$ProjectStatusEnumMap = {
  ProjectStatus.planning: 'planning',
  ProjectStatus.active: 'active',
  ProjectStatus.onHold: 'onHold',
  ProjectStatus.completed: 'completed',
  ProjectStatus.cancelled: 'cancelled',
};

const _$ProjectPriorityEnumMap = {
  ProjectPriority.low: 'low',
  ProjectPriority.medium: 'medium',
  ProjectPriority.high: 'high',
  ProjectPriority.urgent: 'urgent',
};
