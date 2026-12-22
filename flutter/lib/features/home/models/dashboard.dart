import 'package:json_annotation/json_annotation.dart';

import '../../projects/models/project.dart';
import '../../tasks/models/task.dart';

part 'dashboard.g.dart';

/// Task counters of `GET /dashboard` (scope: [Dashboard.allTasks]).
@JsonSerializable(createToJson: false)
class DashboardTaskStats {
  const DashboardTaskStats({
    required this.total,
    required this.byStatus,
    required this.overdue,
    required this.dueToday,
    required this.dueThisWeek,
    required this.completedThisWeek,
  });

  factory DashboardTaskStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardTaskStatsFromJson(json);

  final int total;

  /// Keyed by the API status name (`todo`, `inProgress`, …).
  final Map<String, int> byStatus;
  final int overdue;
  final int dueToday;
  final int dueThisWeek;
  final int completedThisWeek;

  int count(TaskStatus status) => byStatus[status.name] ?? 0;
}

@JsonSerializable(createToJson: false)
class DashboardProjectStats {
  const DashboardProjectStats({required this.total, required this.byStatus});

  factory DashboardProjectStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardProjectStatsFromJson(json);

  final int total;
  final Map<String, int> byStatus;

  int count(ProjectStatus status) => byStatus[status.name] ?? 0;
}

/// An open project with the progress of its tasks.
@JsonSerializable(createToJson: false)
class DashboardProject {
  const DashboardProject({
    required this.id,
    required this.name,
    required this.status,
    required this.priority,
    this.dueDate,
    required this.taskCount,
    required this.doneCount,
  });

  factory DashboardProject.fromJson(Map<String, dynamic> json) =>
      _$DashboardProjectFromJson(json);

  final int id;
  final String name;
  @JsonKey(unknownEnumValue: ProjectStatus.unknown)
  final ProjectStatus status;
  @JsonKey(unknownEnumValue: ProjectPriority.unknown)
  final ProjectPriority priority;
  final DateTime? dueDate;
  final int taskCount;
  final int doneCount;

  /// 0..1; 0 without tasks.
  double get progress => taskCount == 0 ? 0 : doneCount / taskCount;
}

@JsonSerializable(createToJson: false)
class DashboardTeam {
  const DashboardTeam({
    required this.members,
    required this.active,
    required this.online,
  });

  factory DashboardTeam.fromJson(Map<String, dynamic> json) =>
      _$DashboardTeamFromJson(json);

  final int members;
  final int active;
  final int online;
}

/// `GET /api/v1/dashboard`: the caller's workspace at a glance, scoped by
/// their permissions.
@JsonSerializable(createToJson: false)
class Dashboard {
  const Dashboard({
    required this.scope,
    required this.tasks,
    required this.projects,
    required this.focus,
    required this.activeProjects,
    this.team,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) =>
      _$DashboardFromJson(json);

  /// `{tasks: all|assigned, projects: all|own}`.
  final Map<String, String> scope;
  final DashboardTaskStats tasks;
  final DashboardProjectStats projects;

  /// Open tasks that are urgent/high or due within a week, earliest first.
  final List<Task> focus;
  final List<DashboardProject> activeProjects;

  /// Only for admins and members who manage users.
  final DashboardTeam? team;

  bool get allTasks => scope['tasks'] != 'assigned';
  bool get allProjects => scope['projects'] != 'own';
}
