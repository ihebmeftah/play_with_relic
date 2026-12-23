// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskProject _$TaskProjectFromJson(Map<String, dynamic> json) =>
    TaskProject(id: (json['id'] as num).toInt(), name: json['name'] as String);

TaskAssignee _$TaskAssigneeFromJson(Map<String, dynamic> json) => TaskAssignee(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
);

Task _$TaskFromJson(Map<String, dynamic> json) => Task(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  status: $enumDecode(
    _$TaskStatusEnumMap,
    json['status'],
    unknownValue: TaskStatus.unknown,
  ),
  priority: $enumDecode(
    _$TaskPriorityEnumMap,
    json['priority'],
    unknownValue: TaskPriority.unknown,
  ),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  project: json['project'] == null
      ? null
      : TaskProject.fromJson(json['project'] as Map<String, dynamic>),
  assignee: json['assignee'] == null
      ? null
      : TaskAssignee.fromJson(json['assignee'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

const _$TaskStatusEnumMap = {
  TaskStatus.todo: 'todo',
  TaskStatus.inProgress: 'inProgress',
  TaskStatus.inReview: 'inReview',
  TaskStatus.done: 'done',
  TaskStatus.unknown: 'unknown',
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
  TaskPriority.urgent: 'urgent',
  TaskPriority.unknown: 'unknown',
};
