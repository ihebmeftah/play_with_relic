import '../core/exceptions/app_exception.dart';
import '../entities/account.dart';
import '../entities/permission.dart';
import '../entities/project.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import 'meeting_service.dart';
import 'task_service.dart';

typedef CalendarView = ({
  List<Project> projects,
  List<TaskView> tasks,
  List<MeetingView> meetings,
});

/// Everything dated between two days: projects that start or are due,
/// tasks that are due, meetings. Scoped like the lists they come from.
class CalendarService {
  CalendarService(
    this._projects,
    this._tasks,
    this._taskService,
    this._meetings,
  );

  final ProjectRepository _projects;
  final TaskRepository _tasks;
  final TaskService _taskService;
  final MeetingService _meetings;

  static const maxDays = 100;

  /// [from] and [to] are calendar days (UTC midnight), both included.
  /// Meetings are instants and the caller's time zone is unknown, so they
  /// cover the two days in every zone: the client places them.
  Future<CalendarView> between(
    Account caller,
    DateTime from,
    DateTime to,
  ) async {
    if (to.isBefore(from)) {
      throw ValidationException({'to': 'Must not be before from'});
    }
    if (to.difference(from).inDays >= maxDays) {
      throw ValidationException({'to': 'At most $maxDays days at once'});
    }
    bool inside(DateTime? day) =>
        day != null && !day.isBefore(from) && !day.isAfter(to);

    final projects = await _projects.findAllByAdmin(
      caller.orgId,
      visibleTo: caller.can(Permission.projectsViewAll) ? null : caller.id,
    );
    final tasks = await _tasks.findAllByAdmin(caller.orgId, (
      projectId: null,
      withoutProject: false,
      status: null,
      assigneeId: caller.can(Permission.tasksViewAll) ? null : caller.id,
      search: null,
    ));
    return (
      projects: [
        for (final p in projects)
          if (inside(p.startDate) || inside(p.dueDate)) p,
      ],
      tasks: await _taskService.viewsOf(
        tasks.where((t) => inside(t.dueDate)).toList()
          ..sort(TaskService.boardOrder),
      ),
      meetings: await _meetings.list(
        caller,
        from: from.subtract(const Duration(hours: 14)),
        to: to.add(const Duration(days: 1, hours: 12)),
      ),
    );
  }
}
