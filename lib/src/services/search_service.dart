import '../entities/account.dart';
import '../entities/permission.dart';
import '../entities/project.dart';
import '../entities/task_enums.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import 'meeting_service.dart';
import 'task_service.dart';
import 'workspace.dart';

/// A found person; [canMessage] = the caller may open a chat with them.
typedef PersonHit = ({Account account, bool canMessage});

typedef SearchResults = ({
  List<TaskView> tasks,
  List<Project> projects,
  List<PersonHit> people,
  List<MeetingView> meetings,
});

/// Search across what the caller can see (case-insensitive substring):
/// task and meeting titles, project names, people's names and emails.
class SearchService {
  SearchService(
    this._projects,
    this._tasks,
    this._taskService,
    this._meetings,
    this._workspace, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final ProjectRepository _projects;
  final TaskRepository _tasks;
  final TaskService _taskService;
  final MeetingService _meetings;
  final Workspace _workspace;
  final DateTime Function() _now;

  /// At most this many of each kind.
  static const limit = 6;

  /// People are found by whoever sees them elsewhere: in the inbox, or in
  /// a team / assignee picker.
  static const _seesPeople = {
    Permission.inbox,
    Permission.usersView,
    Permission.usersCreate,
    Permission.usersUpdate,
    Permission.usersDelete,
    Permission.projectsCreate,
    Permission.projectsUpdate,
    Permission.tasksCreate,
    Permission.tasksUpdate,
    Permission.meetingsCreate,
  };

  Future<SearchResults> search(Account caller, String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      return (
        tasks: const <TaskView>[],
        projects: const <Project>[],
        people: const <PersonHit>[],
        meetings: const <MeetingView>[],
      );
    }
    final needle = q.toLowerCase();
    bool matches(String s) => s.toLowerCase().contains(needle);

    final tasks = await _tasks.findAllByAdmin(caller.orgId, (
      projectId: null,
      withoutProject: false,
      status: null,
      assigneeId: caller.can(Permission.tasksViewAll) ? null : caller.id,
      search: q,
    ));
    // Open tasks first, then the board's order.
    tasks.sort((a, b) {
      int rank(TaskStatus s) => s == TaskStatus.done ? 1 : 0;
      final byOpen = rank(a.status).compareTo(rank(b.status));
      return byOpen != 0 ? byOpen : TaskService.boardOrder(a, b);
    });

    final projects = await _projects.findPageByAdmin(
      caller.orgId,
      (page: 1, pageSize: limit),
      (status: null, priority: null, departmentId: null, search: q),
      visibleTo: caller.can(Permission.projectsViewAll) ? null : caller.id,
    );

    final people = !_seesPeople.any(caller.can)
        ? const <PersonHit>[]
        : [
            for (final a in await _workspace.members(caller.orgId))
              if (a.ref != caller.ref &&
                  isActiveAccount(a) &&
                  (matches(a.name) || matches(a.email)))
                (
                  account: a,
                  canMessage:
                      caller.can(Permission.inbox) && a.can(Permission.inbox),
                ),
          ];

    // Nearest to now first.
    final now = _now();
    Duration away(MeetingView v) => v.meeting.startsAt.difference(now).abs();
    final meetings =
        (await _meetings.list(caller))
            .where((v) => matches(v.meeting.title))
            .toList()
          ..sort((a, b) => away(a).compareTo(away(b)));

    return (
      tasks: await _taskService.viewsOf(tasks.take(limit).toList()),
      projects: projects.items,
      people: people.take(limit).toList(),
      meetings: meetings.take(limit).toList(),
    );
  }
}
