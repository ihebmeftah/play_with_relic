import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/project/create_project_dto.dart';
import 'package:play_with_relic/src/dtos/task/create_task_dto.dart';
import 'package:play_with_relic/src/dtos/task/update_task_dto.dart';
import 'package:play_with_relic/src/entities/task_enums.dart';
import 'package:play_with_relic/src/services/project_service.dart';
import 'package:play_with_relic/src/services/task_service.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';
import '../support/fake_department_repository.dart';
import '../support/fake_project_repository.dart';
import '../support/fake_task_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository users;
  late ProjectService projects;
  late TaskService service;
  const me = 1;
  const other = 2;
  const all = (
    projectId: null,
    withoutProject: false,
    status: null,
    assigneeId: null,
    search: null,
  );

  setUp(() {
    users = FakeUserRepository();
    final projectRepo = FakeProjectRepository();
    projects = ProjectService(
      projectRepo,
      FakeDepartmentRepository(users),
      users,
      fakeAttachments(),
    );
    service = TaskService(
      FakeTaskRepository(),
      projectRepo,
      users,
      fakeAttachments(),
    );
  });

  Future<int> user(int adminId, String email) async => (await users.create(
    name: 'Ada',
    email: email,
    passwordHash: 'h',
    adminId: adminId,
  )).id;

  Future<int> project(int adminId, [String name = 'Apollo']) async =>
      (await projects.create(
        adminId,
        CreateProjectDto(name: name),
        by: testCaller,
      )).project.id;

  test('create applies defaults; a task may have no project', () async {
    final v = await service.create(
      me,
      const CreateTaskDto(title: 'Write docs', description: '  '),
      by: testCaller,
    );
    expect(v.task.status, TaskStatus.todo);
    expect(v.task.priority, TaskPriority.medium);
    expect(v.task.description, isNull);
    expect(v.task.projectId, isNull);
    expect(v.project, isNull);
  });

  test('create resolves project, assignee and due date', () async {
    final p = await project(me);
    final u = await user(me, 'ada@x.io');
    final v = await service.create(
      me,
      CreateTaskDto(
        title: 'Design',
        dueDate: '2026-03-01',
        projectId: p,
        assigneeId: u,
      ),
      by: testCaller,
    );
    expect(v.project?.name, 'Apollo');
    expect(v.assignee?.id, u);
    expect(v.task.dueDate, DateTime.utc(2026, 3, 1));
  });

  test('another admin\'s project or assignee is 422', () async {
    final theirs = await project(other);
    final theirUser = await user(other, 'bob@x.io');
    expect(
      () => service.create(
        me,
        CreateTaskDto(title: 'x', projectId: theirs),
        by: testCaller,
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.details,
          'details',
          contains('projectId'),
        ),
      ),
    );
    expect(
      () => service.create(
        me,
        CreateTaskDto(title: 'x', assigneeId: theirUser),
        by: testCaller,
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test(
    'list filters by project / standalone and sorts for the board',
    () async {
      final p = await project(me);
      await service.create(
        me,
        CreateTaskDto(title: 'low', projectId: p, priority: TaskPriority.low),
        by: testCaller,
      );
      await service.create(
        me,
        CreateTaskDto(
          title: 'urgent',
          projectId: p,
          priority: TaskPriority.urgent,
        ),
        by: testCaller,
      );
      await service.create(
        me,
        CreateTaskDto(title: 'due soon', projectId: p, dueDate: '2026-01-01'),
        by: testCaller,
      );
      await service.create(
        me,
        CreateTaskDto(title: 'due later', projectId: p, dueDate: '2026-06-01'),
        by: testCaller,
      );
      await service.create(
        me,
        const CreateTaskDto(title: 'solo'),
        by: testCaller,
      );
      await service.create(
        other,
        const CreateTaskDto(title: 'not mine'),
        by: testCaller,
      );

      final inProject = await service.list(me, (
        projectId: p,
        withoutProject: false,
        status: null,
        assigneeId: null,
        search: null,
      ));
      expect(inProject.map((v) => v.task.title), [
        'urgent',
        'due soon',
        'due later',
        'low',
      ]);

      final solo = await service.list(me, (
        projectId: null,
        withoutProject: true,
        status: null,
        assigneeId: null,
        search: null,
      ));
      expect(solo.map((v) => v.task.title), ['solo']);
      expect((await service.list(me, all)).length, 5);
    },
  );

  test('list by another admin\'s project is 404', () async {
    final theirs = await project(other);
    expect(
      () => service.list(me, (
        projectId: theirs,
        withoutProject: false,
        status: null,
        assigneeId: null,
        search: null,
      )),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('update moves status only; null clears, absent keeps', () async {
    final p = await project(me);
    final id = (await service.create(
      me,
      CreateTaskDto(title: 'Card', projectId: p, dueDate: '2026-02-02'),
      by: testCaller,
    )).task.id;

    var v = await service.update(
      me,
      id,
      UpdateTaskDto.validated({'status': 'inProgress'}),
      by: testCaller,
    );
    expect(v.task.status, TaskStatus.inProgress);
    expect(v.task.projectId, p);
    expect(v.task.dueDate, DateTime.utc(2026, 2, 2));
    expect(v.task.updatedAt, isNotNull);

    v = await service.update(
      me,
      id,
      UpdateTaskDto.validated({'projectId': null, 'dueDate': null}),
      by: testCaller,
    );
    expect(v.task.projectId, isNull);
    expect(v.task.dueDate, isNull);
    expect(v.task.status, TaskStatus.inProgress);
  });

  test('another admin\'s task is 404 on read, update, delete', () async {
    final id = (await service.create(
      other,
      const CreateTaskDto(title: 'theirs'),
      by: testCaller,
    )).task.id;
    expect(() => service.getById(me, id), throwsA(isA<NotFoundException>()));
    expect(
      () => service.update(
        me,
        id,
        const UpdateTaskDto(title: 'x'),
        by: testCaller,
      ),
      throwsA(isA<NotFoundException>()),
    );
    expect(() => service.delete(me, id), throwsA(isA<NotFoundException>()));
  });
}
