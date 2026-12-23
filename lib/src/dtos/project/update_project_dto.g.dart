// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_project_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateProjectDto _$UpdateProjectDtoFromJson(Map<String, dynamic> json) =>
    _UpdateProjectDto(
      name: json['name'] as String?,
      description: json['description'] as String?,
      status: $enumDecodeNullable(_$ProjectStatusEnumMap, json['status']),
      priority: $enumDecodeNullable(_$ProjectPriorityEnumMap, json['priority']),
      startDate: json['startDate'] as String?,
      dueDate: json['dueDate'] as String?,
      departmentId: (json['departmentId'] as num?)?.toInt(),
      leadId: (json['leadId'] as num?)?.toInt(),
      addAttachmentIds:
          (json['addAttachmentIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      removeAttachmentIds:
          (json['removeAttachmentIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
    );

Map<String, dynamic> _$UpdateProjectDtoToJson(_UpdateProjectDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'status': _$ProjectStatusEnumMap[instance.status],
      'priority': _$ProjectPriorityEnumMap[instance.priority],
      'startDate': instance.startDate,
      'dueDate': instance.dueDate,
      'departmentId': instance.departmentId,
      'leadId': instance.leadId,
      'addAttachmentIds': instance.addAttachmentIds,
      'removeAttachmentIds': instance.removeAttachmentIds,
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
