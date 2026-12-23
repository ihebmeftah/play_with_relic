import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/project_enums.dart';
import '../../entities/task_enums.dart';
import '../../services/dashboard_service.dart';
import '../project/project_schemas.dart';
import '../task/task_response_dto.dart';

part 'dashboard_response_dto.freezed.dart';
part 'dashboard_response_dto.g.dart';

/// Task counters (`byStatus` keyed by [TaskStatus] name).
@freezed
abstract class DashboardTaskStatsDto with _$DashboardTaskStatsDto {
  const factory DashboardTaskStatsDto({
    required int total,
    required Map<String, int> byStatus,
    required int overdue,
    required int dueToday,
    required int dueThisWeek,
    required int completedThisWeek,
  }) = _DashboardTaskStatsDto;

  factory DashboardTaskStatsDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardTaskStatsDtoFromJson(json);
}

/// Project counters (`byStatus` keyed by [ProjectStatus] name).
@freezed
abstract class DashboardProjectStatsDto with _$DashboardProjectStatsDto {
  const factory DashboardProjectStatsDto({
    required int total,
    required Map<String, int> byStatus,
  }) = _DashboardProjectStatsDto;

  factory DashboardProjectStatsDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardProjectStatsDtoFromJson(json);
}

/// An open project with the progress of its tasks.
@freezed
abstract class DashboardProjectDto with _$DashboardProjectDto {
  const factory DashboardProjectDto({
    required int id,
    required String name,
    required ProjectStatus status,
    required ProjectPriority priority,
    String? dueDate,
    required int taskCount,
    required int doneCount,
  }) = _DashboardProjectDto;

  factory DashboardProjectDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardProjectDtoFromJson(json);
}

@freezed
abstract class DashboardTeamDto with _$DashboardTeamDto {
  const factory DashboardTeamDto({
    required int members,
    required int active,
    required int online,
  }) = _DashboardTeamDto;

  factory DashboardTeamDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardTeamDtoFromJson(json);
}

/// `GET /dashboard`. `scope.tasks` is `all` or `assigned`, `scope.projects`
/// `all` or `own` (the caller lacks the `viewAll` permission).
@freezed
abstract class DashboardResponseDto with _$DashboardResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory DashboardResponseDto({
    required String today,
    required Map<String, String> scope,
    required DashboardTaskStatsDto tasks,
    required DashboardProjectStatsDto projects,
    required List<TaskResponseDto> focus,
    required List<DashboardProjectDto> activeProjects,
    DashboardTeamDto? team,
  }) = _DashboardResponseDto;

  factory DashboardResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardResponseDtoFromJson(json);

  factory DashboardResponseDto.fromView(DashboardView v) =>
      DashboardResponseDto(
        today: formatDay(v.today),
        scope: {
          'tasks': v.allTasks ? 'all' : 'assigned',
          'projects': v.allProjects ? 'all' : 'own',
        },
        tasks: DashboardTaskStatsDto(
          total: v.tasks.total,
          byStatus: {
            for (final e in v.tasks.byStatus.entries) e.key.name: e.value,
          },
          overdue: v.tasks.overdue,
          dueToday: v.tasks.dueToday,
          dueThisWeek: v.tasks.dueThisWeek,
          completedThisWeek: v.tasks.completedThisWeek,
        ),
        projects: DashboardProjectStatsDto(
          total: v.projects.values.fold(0, (a, b) => a + b),
          byStatus: {for (final e in v.projects.entries) e.key.name: e.value},
        ),
        focus: [
          for (final f in v.focus)
            TaskResponseDto.fromEntity(
              f.task,
              project: f.project,
              assignee: f.assignee,
              attachments: f.attachments,
            ),
        ],
        activeProjects: [
          for (final p in v.activeProjects)
            DashboardProjectDto(
              id: p.project.id,
              name: p.project.name,
              status: p.project.status,
              priority: p.project.priority,
              dueDate: p.project.dueDate == null
                  ? null
                  : formatDay(p.project.dueDate!),
              taskCount: p.taskCount,
              doneCount: p.doneCount,
            ),
        ],
        team: v.team == null
            ? null
            : DashboardTeamDto(
                members: v.team!.members,
                active: v.team!.active,
                online: v.team!.online,
              ),
      );
}
