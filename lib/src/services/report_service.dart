import '../core/exceptions/app_exception.dart';
import '../dtos/project/project_schemas.dart' show formatDay;
import '../entities/account.dart';
import '../entities/permission.dart';
import '../entities/project.dart';
import '../entities/project_enums.dart';
import '../entities/report.dart';
import '../entities/task.dart';
import '../entities/task_enums.dart';
import '../entities/user.dart';
import '../repositories/department_repository.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/user_repository.dart';
import 'meeting_service.dart';

/// What to report on. [from] / [to] are calendar days, both included
/// (`null` = no limit); [utcOffset] is the caller's, for clock times and
/// "today".
typedef ReportQuery = ({
  DateTime? from,
  DateTime? to,
  int? projectId,
  Duration utcOffset,
});

/// Builds reports as plain tables; rendering them to a file is not its
/// job. Scoped like the lists: a user without `tasks.viewAll` /
/// `projects.viewAll` reports on their own work, and the team report needs
/// a `users.*` permission (403).
///
/// The period keeps tasks **due** in it, projects **running** in it (those
/// without any date are left out) and meetings **starting** in it.
class ReportService {
  ReportService(
    this._tasks,
    this._projects,
    this._users,
    this._departments,
    this._meetings, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final TaskRepository _tasks;
  final ProjectRepository _projects;
  final UserRepository _users;
  final DepartmentRepository _departments;
  final MeetingService _meetings;
  final DateTime Function() _now;

  static const _teamPermissions = {
    Permission.usersView,
    Permission.usersCreate,
    Permission.usersUpdate,
    Permission.usersDelete,
  };

  Future<Report> build(Account caller, ReportType type, ReportQuery q) async {
    final (from, to) = (q.from, q.to);
    if (from != null && to != null && to.isBefore(from)) {
      throw ValidationException({'to': 'Must not be before from'});
    }
    if (type == ReportType.team && !_teamPermissions.any(caller.can)) {
      throw const ForbiddenException('Requires a users.* permission');
    }
    final Project? project = q.projectId == null
        ? null
        : await _visibleProject(caller, q.projectId!);

    final (summary, columns, rows) = await switch (type) {
      ReportType.tasks => _tasksReport(caller, q),
      ReportType.projects => _projectsReport(caller, q),
      ReportType.team => _teamReport(caller, q),
      ReportType.meetings => _meetingsReport(caller, q),
    };
    final ownOnly = switch (type) {
      ReportType.tasks => !caller.can(Permission.tasksViewAll),
      ReportType.projects => !caller.can(Permission.projectsViewAll),
      ReportType.team => false,
      ReportType.meetings => caller is UserAccount,
    };
    return Report(
      type: type,
      generatedAt: '${_clock(_now().toUtc(), q)} ${_offset(q.utcOffset)}',
      subtitle: [
        switch ((from, to)) {
          (null, null) => 'All dates',
          (final f?, null) => 'From ${formatDay(f)}',
          (null, final t?) => 'Until ${formatDay(t)}',
          (final f?, final t?) => '${formatDay(f)} to ${formatDay(t)}',
        },
        if (project != null) 'Project: ${project.name}',
        if (ownOnly) 'Only what ${caller.name} can see',
      ].join(' - '),
      summary: summary,
      columns: columns,
      rows: rows,
    );
  }

  Future<_Content> _tasksReport(Account caller, ReportQuery q) async {
    final tasks = (await _visibleTasks(
      caller,
      q.projectId,
    )).where((t) => _inPeriod(t.dueDate, q)).toList()..sort(_byDueDate);
    final projects = {
      for (final p in await _projects.findByIds({
        for (final t in tasks) ?t.projectId,
      }))
        p.id: p,
    };
    final users = {
      for (final u in await _users.findByIds({
        for (final t in tasks) ?t.assigneeId,
      }))
        u.id: u,
    };
    final today = _today(q);
    return (
      _taskSummary(tasks, today),
      const [
        ReportColumn('Title', flex: 5),
        ReportColumn('Project', flex: 3),
        ReportColumn('Status'),
        ReportColumn('Priority'),
        ReportColumn('Assignee', flex: 3),
        ReportColumn('Due date'),
        ReportColumn('Overdue'),
      ],
      [
        for (final t in tasks)
          [
            t.title,
            projects[t.projectId]?.name ?? '',
            _status(t.status),
            _capital(t.priority.name),
            users[t.assigneeId]?.name ?? '',
            _day(t.dueDate),
            _overdue(t, today) ? 'Yes' : '',
          ],
      ],
    );
  }

  Future<_Content> _projectsReport(Account caller, ReportQuery q) async {
    final all = await _projects.findAllByAdmin(
      caller.orgId,
      visibleTo: caller.can(Permission.projectsViewAll) ? null : caller.id,
    );
    final projects = [
      for (final p in all)
        if ((q.projectId == null || p.id == q.projectId) && _running(p, q)) p,
    ];
    final tasks = await _visibleTasks(caller, q.projectId);
    final users = {
      for (final u in await _users.findAllByAdmin(caller.orgId)) u.id: u,
    };
    final departments = await _departmentNames(caller.orgId);
    int count(ProjectStatus s) => projects.where((p) => p.status == s).length;
    return (
      [
        (label: 'Projects', value: '${projects.length}'),
        for (final s in ProjectStatus.values)
          if (count(s) > 0) (label: _projectStatus(s), value: '${count(s)}'),
      ],
      const [
        ReportColumn('Project', flex: 4),
        ReportColumn('Status'),
        ReportColumn('Priority'),
        ReportColumn('Department', flex: 3),
        ReportColumn('Lead', flex: 3),
        ReportColumn('Start'),
        ReportColumn('Due'),
        ReportColumn('Tasks', flex: 1, numeric: true),
        ReportColumn('Done', flex: 1, numeric: true),
        ReportColumn('Progress', numeric: true),
      ],
      [
        for (final p in projects)
          () {
            final own = tasks.where((t) => t.projectId == p.id);
            final done = own.where((t) => t.status == TaskStatus.done).length;
            return [
              p.name,
              _projectStatus(p.status),
              _capital(p.priority.name),
              departments[p.departmentId] ?? '',
              users[p.leadId]?.name ?? '',
              _day(p.startDate),
              _day(p.dueDate),
              '${own.length}',
              '$done',
              _percent(done, own.length),
            ];
          }(),
      ],
    );
  }

  Future<_Content> _teamReport(Account caller, ReportQuery q) async {
    final users = await _users.findAllByAdmin(caller.orgId);
    final departments = await _departmentNames(caller.orgId);
    // Workload is about everyone, whatever tasks the caller sees one by
    // one: only counts are shown.
    final tasks = (await _tasksOf(
      caller.orgId,
      projectId: q.projectId,
    )).where((t) => _inPeriod(t.dueDate, q)).toList();
    final today = _today(q);
    return (
      [
        (label: 'People', value: '${users.length}'),
        (
          label: 'Active',
          value: '${users.where((User u) => u.isActive).length}',
        ),
        (
          label: 'Assigned tasks',
          value: '${tasks.where((t) => t.assigneeId != null).length}',
        ),
        (
          label: 'Unassigned tasks',
          value: '${tasks.where((t) => t.assigneeId == null).length}',
        ),
      ],
      const [
        ReportColumn('Name', flex: 3),
        ReportColumn('Email', flex: 4),
        ReportColumn('Department', flex: 3),
        ReportColumn('Active'),
        ReportColumn('Tasks', flex: 1, numeric: true),
        ReportColumn('Open', flex: 1, numeric: true),
        ReportColumn('Overdue', numeric: true),
        ReportColumn('Done', flex: 1, numeric: true),
        ReportColumn('Completion', numeric: true),
      ],
      [
        for (final u in users)
          () {
            final own = tasks.where((t) => t.assigneeId == u.id);
            final done = own.where((t) => t.status == TaskStatus.done).length;
            return [
              u.name,
              u.email,
              departments[u.departmentId] ?? '',
              u.isActive ? 'Yes' : 'No',
              '${own.length}',
              '${own.length - done}',
              '${own.where((t) => _overdue(t, today)).length}',
              '$done',
              _percent(done, own.length),
            ];
          }(),
      ],
    );
  }

  Future<_Content> _meetingsReport(Account caller, ReportQuery q) async {
    final meetings = [
      for (final v in await _meetings.list(caller))
        if ((q.projectId == null || v.meeting.projectId == q.projectId) &&
            _inPeriod(_dayOf(v.meeting.startsAt.add(q.utcOffset)), q))
          v,
    ];
    final minutes = meetings.fold(
      0,
      (sum, v) =>
          sum + v.meeting.endsAt.difference(v.meeting.startsAt).inMinutes,
    );
    String names(MeetingView v, {required bool required}) => v.attendees
        .where((a) => a.required == required)
        .map((a) => a.account.name)
        .join(', ');
    return (
      [
        (label: 'Meetings', value: '${meetings.length}'),
        (label: 'Total time', value: _duration(minutes)),
      ],
      [
        const ReportColumn('Title', flex: 4),
        ReportColumn('Starts (${_offset(q.utcOffset)})', flex: 3),
        const ReportColumn('Duration'),
        const ReportColumn('Organizer', flex: 2),
        const ReportColumn('Required', flex: 4),
        const ReportColumn('Optional', flex: 4),
        const ReportColumn('Location', flex: 3),
        const ReportColumn('Project', flex: 3),
      ],
      [
        for (final v in meetings)
          [
            v.meeting.title,
            _clock(v.meeting.startsAt, q),
            _duration(
              v.meeting.endsAt.difference(v.meeting.startsAt).inMinutes,
            ),
            v.organizer?.name ?? '',
            names(v, required: true),
            names(v, required: false),
            v.meeting.location ?? '',
            v.project?.name ?? '',
          ],
      ],
    );
  }

  /// A project filter outside what the caller sees is 404.
  Future<Project> _visibleProject(Account caller, int id) async {
    final p = await _projects.findById(id);
    final visible =
        p != null &&
        p.adminId == caller.orgId &&
        (caller.can(Permission.projectsViewAll) ||
            (await _projects.idsVisibleTo(
              caller.orgId,
              caller.id,
            )).contains(id));
    if (!visible) throw NotFoundException('Project $id not found');
    return p;
  }

  Future<List<Task>> _visibleTasks(Account caller, int? projectId) => _tasksOf(
    caller.orgId,
    projectId: projectId,
    assigneeId: caller.can(Permission.tasksViewAll) ? null : caller.id,
  );

  Future<List<Task>> _tasksOf(int org, {int? projectId, int? assigneeId}) =>
      _tasks.findAllByAdmin(org, (
        projectId: projectId,
        withoutProject: false,
        status: null,
        assigneeId: assigneeId,
        search: null,
      ));

  Future<Map<int, String>> _departmentNames(int org) async => {
    for (final d in await _departments.findAllByAdmin(org)) d.id: d.name,
  };

  static List<({String label, String value})> _taskSummary(
    List<Task> tasks,
    DateTime today,
  ) {
    final done = tasks.where((t) => t.status == TaskStatus.done).length;
    return [
      (label: 'Tasks', value: '${tasks.length}'),
      (label: 'Open', value: '${tasks.length - done}'),
      (
        label: 'Overdue',
        value: '${tasks.where((t) => _overdue(t, today)).length}',
      ),
      (label: 'Done', value: '$done'),
      (label: 'Completion', value: _percent(done, tasks.length)),
    ];
  }

  static bool _inPeriod(DateTime? day, ReportQuery q) {
    if (q.from == null && q.to == null) return true;
    return day != null &&
        (q.from == null || !day.isBefore(q.from!)) &&
        (q.to == null || !day.isAfter(q.to!));
  }

  /// Whether [p] runs during the period; a missing start or due date is
  /// open-ended.
  static bool _running(Project p, ReportQuery q) {
    if (q.from == null && q.to == null) return true;
    if (p.startDate == null && p.dueDate == null) return false;
    return (q.to == null || !(p.startDate?.isAfter(q.to!) ?? false)) &&
        (q.from == null || !(p.dueDate?.isBefore(q.from!) ?? false));
  }

  static bool _overdue(Task t, DateTime today) =>
      t.status != TaskStatus.done && (t.dueDate?.isBefore(today) ?? false);

  /// Earliest due date first (none last), then most urgent.
  static int _byDueDate(Task a, Task b) {
    final (da, db) = (a.dueDate, b.dueDate);
    if (da != db) {
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    }
    return b.priority.index.compareTo(a.priority.index);
  }

  DateTime _today(ReportQuery q) => _dayOf(_now().toUtc().add(q.utcOffset));

  static DateTime _dayOf(DateTime t) => DateTime.utc(t.year, t.month, t.day);

  static String _day(DateTime? d) => d == null ? '' : formatDay(d);

  /// `YYYY-MM-DD HH:MM` for the caller.
  static String _clock(DateTime utc, ReportQuery q) => utc
      .add(q.utcOffset)
      .toIso8601String()
      .substring(0, 16)
      .replaceFirst('T', ' ');

  static String _offset(Duration d) {
    if (d == Duration.zero) return 'UTC';
    final m = d.inMinutes.abs();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'UTC${d.isNegative ? '-' : '+'}${two(m ~/ 60)}:${two(m % 60)}';
  }

  static String _duration(int minutes) => [
    if (minutes >= 60) '${minutes ~/ 60} h',
    if (minutes % 60 > 0 || minutes < 60) '${minutes % 60} min',
  ].join(' ');

  static String _percent(int part, int whole) =>
      whole == 0 ? '' : '${(part * 100 / whole).round()}%';

  static String _capital(String s) => s[0].toUpperCase() + s.substring(1);

  static String _status(TaskStatus s) => switch (s) {
    TaskStatus.todo => 'To do',
    TaskStatus.inProgress => 'In progress',
    TaskStatus.inReview => 'In review',
    TaskStatus.done => 'Done',
  };

  static String _projectStatus(ProjectStatus s) =>
      s == ProjectStatus.onHold ? 'On hold' : _capital(s.name);
}

typedef _Content = (
  List<({String label, String value})> summary,
  List<ReportColumn> columns,
  List<List<String>> rows,
);
