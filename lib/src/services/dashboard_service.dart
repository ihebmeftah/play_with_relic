import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../entities/project.dart';
import '../entities/project_enums.dart';
import '../entities/role.dart';
import '../entities/task.dart';
import '../entities/task_enums.dart';
import '../entities/user.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/user_repository.dart';
import 'attachment_service.dart';
import 'realtime.dart';
import 'task_service.dart';

/// Task counters. Day-based ones use the caller's [DashboardView.today];
/// "open" = not done.
typedef TaskStats = ({
  int total,
  Map<TaskStatus, int> byStatus,
  int overdue,
  int dueToday,
  int dueThisWeek,
  int completedThisWeek,
});

/// A project with the progress of its (visible) tasks.
typedef ProjectProgress = ({Project project, int taskCount, int doneCount});

/// The workspace's users, for callers who manage them.
typedef TeamStats = ({int members, int active, int online});

typedef DashboardView = ({
  DateTime today,
  bool allTasks,
  bool allProjects,
  TaskStats tasks,
  Map<ProjectStatus, int> projects,
  List<TaskView> focus,
  List<ProjectProgress> activeProjects,
  TeamStats? team,
});

/// Read-only workspace overview (`GET /dashboard`). Scoped like the lists
/// it summarises: [DashboardService.overview]'s `taskScope` /
/// `projectScope` are the user id of a caller without `tasks.viewAll` /
/// `projects.viewAll` (only their tasks / projects), `null` for all.
class DashboardService {
  DashboardService(
    this._tasks,
    this._projects,
    this._users,
    this._presence,
    this._attachments,
  );

  final TaskRepository _tasks;
  final ProjectRepository _projects;
  final UserRepository _users;
  final PresenceRegistry _presence;
  final AttachmentService _attachments;

  /// At most this many tasks in [DashboardView.focus].
  static const focusLimit = 8;

  /// At most this many projects in [DashboardView.activeProjects].
  static const activeProjectsLimit = 6;

  Future<DashboardView> overview(
    int adminId, {
    required DateTime today,
    int? taskScope,
    int? projectScope,
    bool withTeam = false,
  }) async {
    final day = DateTime.utc(today.year, today.month, today.day);
    final tasks = await _tasks.findAllByAdmin(adminId, (
      projectId: null,
      withoutProject: false,
      status: null,
      assigneeId: taskScope,
      search: null,
    ));
    final projects = await _projects.findAllByAdmin(
      adminId,
      visibleTo: projectScope,
    );
    final members = await _users.findAllByAdmin(adminId);

    final projectsById = {for (final p in projects) p.id: p};
    final usersById = {for (final u in members) u.id: u};
    final open = tasks.where((t) => t.status != TaskStatus.done).toList();
    final weekStart = day.subtract(Duration(days: day.weekday - 1));
    final weekEnd = day.add(const Duration(days: 6));
    bool overdue(Task t) => t.dueDate != null && t.dueDate!.isBefore(day);

    final focus =
        open
            .where(
              (t) =>
                  t.priority.index >= TaskPriority.high.index ||
                  (t.dueDate != null && !t.dueDate!.isAfter(weekEnd)),
            )
            .toList()
          ..sort(_focusOrder);
    final shown = focus.take(focusLimit).toList();
    final attachments = await _attachments.of(AttachmentTarget.task, [
      for (final t in shown) t.id,
    ]);

    final active =
        projects
            .where(
              (p) =>
                  p.status != ProjectStatus.completed &&
                  p.status != ProjectStatus.cancelled,
            )
            .toList()
          ..sort(_projectOrder);

    return (
      today: day,
      allTasks: taskScope == null,
      allProjects: projectScope == null,
      tasks: (
        total: tasks.length,
        byStatus: {
          for (final s in TaskStatus.values)
            s: tasks.where((t) => t.status == s).length,
        },
        overdue: open.where(overdue).length,
        dueToday: open
            .where((t) => t.dueDate?.isAtSameMomentAs(day) ?? false)
            .length,
        dueThisWeek: open
            .where(
              (t) =>
                  t.dueDate != null &&
                  !t.dueDate!.isBefore(day) &&
                  !t.dueDate!.isAfter(weekEnd),
            )
            .length,
        completedThisWeek: tasks
            .where(
              (t) =>
                  t.status == TaskStatus.done &&
                  !(t.updatedAt ?? t.createdAt).isBefore(weekStart),
            )
            .length,
      ),
      projects: {
        for (final s in ProjectStatus.values)
          s: projects.where((p) => p.status == s).length,
      },
      focus: [
        for (final t in shown)
          (
            task: t,
            project: projectsById[t.projectId],
            assignee: usersById[t.assigneeId],
            attachments: attachments[t.id] ?? const [],
          ),
      ],
      activeProjects: [
        for (final p in active.take(activeProjectsLimit))
          (
            project: p,
            taskCount: tasks.where((t) => t.projectId == p.id).length,
            doneCount: tasks
                .where(
                  (t) => t.projectId == p.id && t.status == TaskStatus.done,
                )
                .length,
          ),
      ],
      team: withTeam ? _team(members) : null,
    );
  }

  TeamStats _team(List<User> members) => (
    members: members.length,
    active: members.where((u) => u.isActive).length,
    online: members
        .where((u) => _presence.isOnline(AccountRef(role: Role.user, id: u.id)))
        .length,
  );

  /// Earliest due date first (overdue on top, none last), then the most
  /// urgent, then newest.
  static int _focusOrder(Task a, Task b) {
    final da = a.dueDate, db = b.dueDate;
    if (da != db) {
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    }
    final p = b.priority.index.compareTo(a.priority.index);
    return p != 0 ? p : b.id.compareTo(a.id);
  }

  /// Active before planning / on hold, then nearest due date (none last).
  static int _projectOrder(Project a, Project b) {
    int rank(Project p) => p.status == ProjectStatus.active ? 0 : 1;
    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    final da = a.dueDate, db = b.dueDate;
    if (da != db) {
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    }
    return b.id.compareTo(a.id);
  }
}
