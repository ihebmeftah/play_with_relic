// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProjectDepartmentDto _$ProjectDepartmentDtoFromJson(
  Map<String, dynamic> json,
) => _ProjectDepartmentDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
);

Map<String, dynamic> _$ProjectDepartmentDtoToJson(
  _ProjectDepartmentDto instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

_ProjectLeadDto _$ProjectLeadDtoFromJson(Map<String, dynamic> json) =>
    _ProjectLeadDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$ProjectLeadDtoToJson(_ProjectLeadDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
    };

_ProjectResponseDto _$ProjectResponseDtoFromJson(Map<String, dynamic> json) =>
    _ProjectResponseDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      status: $enumDecode(_$ProjectStatusEnumMap, json['status']),
      priority: $enumDecode(_$ProjectPriorityEnumMap, json['priority']),
      startDate: json['startDate'] as String?,
      dueDate: json['dueDate'] as String?,
      department: json['department'] == null
          ? null
          : ProjectDepartmentDto.fromJson(
              json['department'] as Map<String, dynamic>,
            ),
      lead: json['lead'] == null
          ? null
          : ProjectLeadDto.fromJson(json['lead'] as Map<String, dynamic>),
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

Map<String, dynamic> _$ProjectResponseDtoToJson(_ProjectResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'status': _$ProjectStatusEnumMap[instance.status]!,
      'priority': _$ProjectPriorityEnumMap[instance.priority]!,
      'startDate': instance.startDate,
      'dueDate': instance.dueDate,
      'department': instance.department?.toJson(),
      'lead': instance.lead?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'attachments': instance.attachments.map((e) => e.toJson()).toList(),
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
