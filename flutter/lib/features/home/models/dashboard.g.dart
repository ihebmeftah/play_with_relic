// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardTaskStats _$DashboardTaskStatsFromJson(Map<String, dynamic> json) =>
    DashboardTaskStats(
      total: (json['total'] as num).toInt(),
      byStatus: Map<String, int>.from(json['byStatus'] as Map),
      overdue: (json['overdue'] as num).toInt(),
      dueToday: (json['dueToday'] as num).toInt(),
      dueThisWeek: (json['dueThisWeek'] as num).toInt(),
      completedThisWeek: (json['completedThisWeek'] as num).toInt(),
    );

DashboardProjectStats _$DashboardProjectStatsFromJson(
  Map<String, dynamic> json,
) => DashboardProjectStats(
  total: (json['total'] as num).toInt(),
  byStatus: Map<String, int>.from(json['byStatus'] as Map),
);

DashboardProject _$DashboardProjectFromJson(Map<String, dynamic> json) =>
    DashboardProject(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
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
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      taskCount: (json['taskCount'] as num).toInt(),
      doneCount: (json['doneCount'] as num).toInt(),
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

DashboardTeam _$DashboardTeamFromJson(Map<String, dynamic> json) =>
    DashboardTeam(
      members: (json['members'] as num).toInt(),
      active: (json['active'] as num).toInt(),
      online: (json['online'] as num).toInt(),
    );

Dashboard _$DashboardFromJson(Map<String, dynamic> json) => Dashboard(
  scope: Map<String, String>.from(json['scope'] as Map),
  tasks: DashboardTaskStats.fromJson(json['tasks'] as Map<String, dynamic>),
  projects: DashboardProjectStats.fromJson(
    json['projects'] as Map<String, dynamic>,
  ),
  focus: (json['focus'] as List<dynamic>)
      .map((e) => Task.fromJson(e as Map<String, dynamic>))
      .toList(),
  activeProjects: (json['activeProjects'] as List<dynamic>)
      .map((e) => DashboardProject.fromJson(e as Map<String, dynamic>))
      .toList(),
  team: json['team'] == null
      ? null
      : DashboardTeam.fromJson(json['team'] as Map<String, dynamic>),
);
