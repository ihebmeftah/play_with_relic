// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskProjectDto _$TaskProjectDtoFromJson(Map<String, dynamic> json) =>
    _TaskProjectDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$TaskProjectDtoToJson(_TaskProjectDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_TaskAssigneeDto _$TaskAssigneeDtoFromJson(Map<String, dynamic> json) =>
    _TaskAssigneeDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$TaskAssigneeDtoToJson(_TaskAssigneeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
    };

_TaskResponseDto _$TaskResponseDtoFromJson(Map<String, dynamic> json) =>
    _TaskResponseDto(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String?,
      status: $enumDecode(_$TaskStatusEnumMap, json['status']),
      priority: $enumDecode(_$TaskPriorityEnumMap, json['priority']),
      dueDate: json['dueDate'] as String?,
      project: json['project'] == null
          ? null
          : TaskProjectDto.fromJson(json['project'] as Map<String, dynamic>),
      assignee: json['assignee'] == null
          ? null
          : TaskAssigneeDto.fromJson(json['assignee'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map(
                (e) =>
                    AttachmentResponseDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <AttachmentResponseDto>[],
    );

Map<String, dynamic> _$TaskResponseDtoToJson(_TaskResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'status': _$TaskStatusEnumMap[instance.status]!,
      'priority': _$TaskPriorityEnumMap[instance.priority]!,
      'dueDate': instance.dueDate,
      'project': instance.project?.toJson(),
      'assignee': instance.assignee?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'attachments': instance.attachments.map((e) => e.toJson()).toList(),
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
