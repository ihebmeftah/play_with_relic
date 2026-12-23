import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/project.dart';
import 'package:play_with_relic/src/entities/project_enums.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/entities/task.dart';
import 'package:play_with_relic/src/entities/task_enums.dart';
import 'package:play_with_relic/src/services/dashboard_service.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';
import '../support/fake_project_repository.dart';
import '../support/fake_task_repository.dart';
import '../support/fake_user_repository.dart';

class _OnlinePresence extends NoPresence {
  const _OnlinePresence(this.online);
  final Set<int> online;
  @override
  bool isOnline(AccountRef account) =>
      account.role == Role.user && online.contains(account.id);
}

void main() {
  // Tuesday 2026-12-22.
  final today = DateTime.utc(2026, 12, 22);
  DateTime day(int offset) => today.add(Duration(days: offset));

  late FakeTaskRepository tasks;
  late FakeProjectRepository projects;
  late FakeUserRepository users;
  late DashboardService service;
  late int ada;

  Future<Task> task(
    String title, {
    TaskStatus status = TaskStatus.todo,
    TaskPriority priority = TaskPriority.medium,
    DateTime? due,
    int? projectId,
    int? assigneeId,
    DateTime? updatedAt,
  }) => tasks.create(
    Task(
      id: 0,
      title: title,
      status: status,
      priority: priority,
      dueDate: due,
      projectId: projectId,
      assigneeId: assigneeId,
      adminId: 1,
      createdAt: day(-30),
      updatedAt: updatedAt,
    ),
  );

  Future<Project> project(String name, ProjectStatus status, {DateTime? due}) =>
      projects.create(
        Project(
          id: 0,
          name: name,
          status: status,
          priority: ProjectPriority.medium,
          dueDate: due,
          adminId: 1,
          createdAt: day(-30),
        ),
      );

  setUp(() async {
    tasks = FakeTaskRepository();
    projects = FakeProjectRepository();
    users = FakeUserRepository();
    ada = (await users.create(
      name: 'Ada',
      email: 'ada@x.io',
      passwordHash: 'h',
      adminId: 1,
    )).id;
    await users.create(
      name: 'Bob',
      email: 'bob@x.io',
      passwordHash: 'h',
      adminId: 1,
    );
    service = DashboardService(
      tasks,
      projects,
      users,
      _OnlinePresence({ada}),
      fakeAttachments(),
    );
  });

  test('counters, focus order and project progress', () async {
    final web = await project('Web', ProjectStatus.active, due: day(10));
    final plan = await project('Plan', ProjectStatus.planning);
    await project('Old', ProjectStatus.completed);
    await task('late', due: day(-2), projectId: web.id, assigneeId: ada);
    await task('today', due: today, status: TaskStatus.inProgress);
    await task('friday', due: day(3), projectId: web.id);
    await task('later', due: day(20));
    await task('urgent', priority: TaskPriority.urgent);
    await task(
      'shipped',
      status: TaskStatus.done,
      projectId: web.id,
      due: day(-5),
      updatedAt: day(-1), // Monday
    );
    await task(
      'last week',
      status: TaskStatus.done,
      updatedAt: day(-3),
      projectId: plan.id,
    );

    final v = await service.overview(1, today: today, withTeam: true);
    expect(v.tasks.total, 7);
    expect(v.tasks.byStatus[TaskStatus.done], 2);
    expect(v.tasks.byStatus[TaskStatus.inProgress], 1);
    expect(v.tasks.overdue, 1); // the done one doesn't count
    expect(v.tasks.dueToday, 1);
    expect(v.tasks.dueThisWeek, 2); // today + friday
    expect(v.tasks.completedThisWeek, 1);
    expect(v.focus.map((f) => f.task.title), [
      'late',
      'today',
      'friday',
      'urgent',
    ]);
    expect(v.focus.first.project?.name, 'Web');
    expect(v.focus.first.assignee?.id, ada);
    expect(v.projects[ProjectStatus.active], 1);
    expect(v.projects.values.fold(0, (a, b) => a + b), 3);
    expect(
      v.activeProjects.map((p) => (p.project.name, p.taskCount, p.doneCount)),
      [('Web', 3, 1), ('Plan', 1, 1)],
    );
    expect(v.team, (members: 2, active: 2, online: 1));
    expect((v.allTasks, v.allProjects), (true, true));
  });

  test('scoped to the caller without viewAll; no team unless asked', () async {
    final web = await project('Web', ProjectStatus.active);
    await project('Other', ProjectStatus.active);
    await task('mine', projectId: web.id, assigneeId: ada, due: today);
    await task('theirs', projectId: web.id, due: today);
    projects.assignedIn[ada] = {web.id};

    final v = await service.overview(
      1,
      today: today,
      taskScope: ada,
      projectScope: ada,
    );
    expect(v.tasks.total, 1);
    expect(v.focus.single.task.title, 'mine');
    expect(v.activeProjects.single.project.name, 'Web');
    expect(v.activeProjects.single.taskCount, 1);
    expect(v.team, isNull);
    expect((v.allTasks, v.allProjects), (false, false));
  });

  test('other workspaces are invisible', () async {
    await tasks.create(
      Task(
        id: 0,
        title: 'x',
        status: TaskStatus.todo,
        priority: TaskPriority.urgent,
        adminId: 2,
        createdAt: today,
      ),
    );
    final v = await service.overview(1, today: today);
    expect(v.tasks.total, 0);
    expect(v.focus, isEmpty);
  });
}
