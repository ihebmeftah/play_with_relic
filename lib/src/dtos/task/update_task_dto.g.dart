// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_task_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateTaskDto _$UpdateTaskDtoFromJson(Map<String, dynamic> json) =>
    _UpdateTaskDto(
      title: json['title'] as String?,
      description: json['description'] as String?,
      status: $enumDecodeNullable(_$TaskStatusEnumMap, json['status']),
      priority: $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']),
      dueDate: json['dueDate'] as String?,
      projectId: (json['projectId'] as num?)?.toInt(),
      assigneeId: (json['assigneeId'] as num?)?.toInt(),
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

Map<String, dynamic> _$UpdateTaskDtoToJson(_UpdateTaskDto instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'status': _$TaskStatusEnumMap[instance.status],
      'priority': _$TaskPriorityEnumMap[instance.priority],
      'dueDate': instance.dueDate,
      'projectId': instance.projectId,
      'assigneeId': instance.assigneeId,
      'addAttachmentIds': instance.addAttachmentIds,
      'removeAttachmentIds': instance.removeAttachmentIds,
    };

const _$TaskStatusEnumMap = {
  TaskStatus.todo: 'todo',
  TaskStatus.inProgress: 'inProgress',
  TaskStatus.inReview: 'inReview',
  TaskStatus.done: 'done',
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
  TaskPriority.urgent: 'urgent',
};
