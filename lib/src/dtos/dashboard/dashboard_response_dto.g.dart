// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardTaskStatsDto _$DashboardTaskStatsDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardTaskStatsDto(
  total: (json['total'] as num).toInt(),
  byStatus: Map<String, int>.from(json['byStatus'] as Map),
  overdue: (json['overdue'] as num).toInt(),
  dueToday: (json['dueToday'] as num).toInt(),
  dueThisWeek: (json['dueThisWeek'] as num).toInt(),
  completedThisWeek: (json['completedThisWeek'] as num).toInt(),
);

Map<String, dynamic> _$DashboardTaskStatsDtoToJson(
  _DashboardTaskStatsDto instance,
) => <String, dynamic>{
  'total': instance.total,
  'byStatus': instance.byStatus,
  'overdue': instance.overdue,
  'dueToday': instance.dueToday,
  'dueThisWeek': instance.dueThisWeek,
  'completedThisWeek': instance.completedThisWeek,
};

_DashboardProjectStatsDto _$DashboardProjectStatsDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardProjectStatsDto(
  total: (json['total'] as num).toInt(),
  byStatus: Map<String, int>.from(json['byStatus'] as Map),
);

Map<String, dynamic> _$DashboardProjectStatsDtoToJson(
  _DashboardProjectStatsDto instance,
) => <String, dynamic>{'total': instance.total, 'byStatus': instance.byStatus};

_DashboardProjectDto _$DashboardProjectDtoFromJson(Map<String, dynamic> json) =>
    _DashboardProjectDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      status: $enumDecode(_$ProjectStatusEnumMap, json['status']),
      priority: $enumDecode(_$ProjectPriorityEnumMap, json['priority']),
      dueDate: json['dueDate'] as String?,
      taskCount: (json['taskCount'] as num).toInt(),
      doneCount: (json['doneCount'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardProjectDtoToJson(
  _DashboardProjectDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'status': _$ProjectStatusEnumMap[instance.status]!,
  'priority': _$ProjectPriorityEnumMap[instance.priority]!,
  'dueDate': instance.dueDate,
  'taskCount': instance.taskCount,
  'doneCount': instance.doneCount,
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

_DashboardTeamDto _$DashboardTeamDtoFromJson(Map<String, dynamic> json) =>
    _DashboardTeamDto(
      members: (json['members'] as num).toInt(),
      active: (json['active'] as num).toInt(),
      online: (json['online'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardTeamDtoToJson(_DashboardTeamDto instance) =>
    <String, dynamic>{
      'members': instance.members,
      'active': instance.active,
      'online': instance.online,
    };

_DashboardResponseDto _$DashboardResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardResponseDto(
  today: json['today'] as String,
  scope: Map<String, String>.from(json['scope'] as Map),
  tasks: DashboardTaskStatsDto.fromJson(json['tasks'] as Map<String, dynamic>),
  projects: DashboardProjectStatsDto.fromJson(
    json['projects'] as Map<String, dynamic>,
  ),
  focus: (json['focus'] as List<dynamic>)
      .map((e) => TaskResponseDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  activeProjects: (json['activeProjects'] as List<dynamic>)
      .map((e) => DashboardProjectDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  team: json['team'] == null
      ? null
      : DashboardTeamDto.fromJson(json['team'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DashboardResponseDtoToJson(
  _DashboardResponseDto instance,
) => <String, dynamic>{
  'today': instance.today,
  'scope': instance.scope,
  'tasks': instance.tasks.toJson(),
  'projects': instance.projects.toJson(),
  'focus': instance.focus.map((e) => e.toJson()).toList(),
  'activeProjects': instance.activeProjects.map((e) => e.toJson()).toList(),
  'team': instance.team?.toJson(),
};
