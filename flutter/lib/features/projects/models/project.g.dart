// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDepartment _$ProjectDepartmentFromJson(Map<String, dynamic> json) =>
    ProjectDepartment(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

ProjectLead _$ProjectLeadFromJson(Map<String, dynamic> json) => ProjectLead(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
);

Project _$ProjectFromJson(Map<String, dynamic> json) => Project(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String?,
  status: $enumDecode(
    _$ProjectStatusEnumMap,
    json['status'],
    unknownValue: ProjectStatus.unknown,
  ),
  priority: $enumDecode(
    _$ProjectPriorityEnumMap,
    json['priority'],
    unknownValue: ProjectPriority.unknown,
  ),
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  department: json['department'] == null
      ? null
      : ProjectDepartment.fromJson(json['department'] as Map<String, dynamic>),
  lead: json['lead'] == null
      ? null
      : ProjectLead.fromJson(json['lead'] as Map<String, dynamic>),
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

const _$ProjectStatusEnumMap = {
  ProjectStatus.planning: 'planning',
  ProjectStatus.active: 'active',
  ProjectStatus.onHold: 'onHold',
  ProjectStatus.completed: 'completed',
  ProjectStatus.cancelled: 'cancelled',
  ProjectStatus.unknown: 'unknown',
};

const _$ProjectPriorityEnumMap = {
  ProjectPriority.low: 'low',
  ProjectPriority.medium: 'medium',
  ProjectPriority.high: 'high',
  ProjectPriority.urgent: 'urgent',
  ProjectPriority.unknown: 'unknown',
};
