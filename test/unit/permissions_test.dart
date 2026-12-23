import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/project/create_project_dto.dart';
import 'package:play_with_relic/src/dtos/project/update_project_dto.dart';
import 'package:play_with_relic/src/dtos/task/create_task_dto.dart';
import 'package:play_with_relic/src/dtos/task/update_task_dto.dart';
import 'package:play_with_relic/src/dtos/user/create_user_dto.dart';
import 'package:play_with_relic/src/dtos/user/update_user_dto.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/admin.dart';
import 'package:play_with_relic/src/entities/permission.dart';
import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/services/project_service.dart';
import 'package:play_with_relic/src/services/task_service.dart';
import 'package:play_with_relic/src/services/user_service.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';
import '../support/fake_admin_repository.dart';
import '../support/fake_department_repository.dart';
import '../support/fake_password_hasher.dart';
import '../support/fake_project_repository.dart';
import '../support/fake_task_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  group('Permission', () {
    test('encode/decode round-trip, unknown keys dropped', () {
      final set = {Permission.inbox, Permission.projectsCreate};
      expect(Permission.encode(set), 'projects.create,inbox');
      expect(Permission.decode('inbox, projects.create,nope,'), set);
      expect(Permission.decode(''), isEmpty);
      expect(Permission.keysOf(set), ['projects.create', 'inbox']);
    });

    test('admins can do everything; users what they were given', () {
      final admin = AdminAccount(
        Admin(id: 1, name: 'A', email: 'a@x.io', createdAt: DateTime(2026)),
      );
      final user = UserAccount(
        User(
          id: 2,
          name: 'U',
          email: 'u@x.io',
          adminId: 1,
          createdAt: DateTime(2026),
          permissions: {Permission.tasksCreate},
        ),
      );
      expect(Permission.values.every(admin.can), isTrue);
      expect(user.can(Permission.tasksCreate), isTrue);
      expect(user.can(Permission.inbox), isFalse);
      expect((admin.orgId, user.orgId), (1, 1));
    });

    test('schemas reject unknown keys', () {
      expect(
        () => UpdateUserDto.validated({
          'permissions': ['tasks.fly'],
        }),
        throwsA(isA<ValidationException>()),
      );
      expect(
        UpdateUserDto.validated({
          'permissions': ['inbox'],
        }).permissions,
        ['inbox'],
      );
    });
  });

  group('visibility', () {
    late FakeUserRepository users;
    late FakeProjectRepository projectRepo;
    late ProjectService projects;
    late TaskService tasks;
    late int ada;
    late int bob;

    setUp(() async {
      users = FakeUserRepository();
      projectRepo = FakeProjectRepository();
      projects = ProjectService(
        projectRepo,
        FakeDepartmentRepository(),
        users,
        fakeAttachments(),
      );
      tasks = TaskService(
        FakeTaskRepository(),
        projectRepo,
        users,
        fakeAttachments(),
      );
      ada = (await users.create(
        name: 'Ada',
        email: 'ada@x.io',
        passwordHash: 'h',
        adminId: 1,
      )).id;
      bob = (await users.create(
        name: 'Bob',
        email: 'bob@x.io',
        passwordHash: 'h',
        adminId: 1,
      )).id;
    });

    test('projects: lead or task in it; others 404', () async {
      final led = (await projects.create(
        1,
        CreateProjectDto(name: 'Led', leadId: ada),
        by: testCaller,
      )).project.id;
      final worked = (await projects.create(
        1,
        const CreateProjectDto(name: 'Worked'),
        by: testCaller,
      )).project.id;
      projectRepo.assignedIn[ada] = {worked};
      final other = (await projects.create(
        1,
        const CreateProjectDto(name: 'Other'),
        by: testCaller,
      )).project.id;

      final page = await projects.list(
        1,
        (page: 1, pageSize: 20),
        (status: null, priority: null, departmentId: null, search: null),
        visibleTo: ada,
      );
      expect(page.items.map((v) => v.project.id).toSet(), {led, worked});
      await projects.getById(1, worked, visibleTo: ada);
      for (final call in [
        () => projects.getById(1, other, visibleTo: ada),
        () => projects.update(
          1,
          other,
          UpdateProjectDto.validated({'name': 'X'}),
          visibleTo: ada,
          by: testCaller,
        ),
        () => projects.delete(1, other, visibleTo: ada),
      ]) {
        await expectLater(call(), throwsA(isA<NotFoundException>()));
      }
      // Unrestricted (admin or viewAll) sees everything.
      await projects.getById(1, other);
    });

    test('a restricted creator becomes lead / assignee', () async {
      final p = await projects.create(
        1,
        const CreateProjectDto(name: 'Mine'),
        visibleTo: ada,
        by: testCaller,
      );
      expect(p.lead?.id, ada);
      final t = await tasks.create(
        1,
        const CreateTaskDto(title: 'Mine'),
        visibleTo: ada,
        by: testCaller,
      );
      expect(t.assignee?.id, ada);
      // An explicit choice wins.
      final t2 = await tasks.create(
        1,
        CreateTaskDto(title: 'For Bob', assigneeId: bob),
        visibleTo: ada,
        by: testCaller,
      );
      expect(t2.assignee?.id, bob);
    });

    test('tasks: only assigned ones', () async {
      final mine = (await tasks.create(
        1,
        CreateTaskDto(title: 'Mine', assigneeId: ada),
        by: testCaller,
      )).task.id;
      final theirs = (await tasks.create(
        1,
        CreateTaskDto(title: 'Theirs', assigneeId: bob),
        by: testCaller,
      )).task.id;
      const all = (
        projectId: null,
        withoutProject: false,
        status: null,
        assigneeId: null,
        search: null,
      );
      expect((await tasks.list(1, all, visibleTo: ada)).map((v) => v.task.id), [
        mine,
      ]);
      expect(
        await tasks.list(1, (
          projectId: null,
          withoutProject: false,
          status: null,
          assigneeId: bob,
          search: null,
        ), visibleTo: ada),
        isEmpty,
      );
      await expectLater(
        tasks.update(
          1,
          theirs,
          UpdateTaskDto.validated({'status': 'done'}),
          visibleTo: ada,
          by: testCaller,
        ),
        throwsA(isA<NotFoundException>()),
      );
      expect((await tasks.list(1, all)).length, 2);
    });
  });

  group('UserService for a user manager', () {
    late UserService service;
    late int manager;

    setUp(() async {
      final users = FakeUserRepository();
      final admins = FakeAdminRepository();
      await admins.create(name: 'A', email: 'a@x.io', passwordHash: 'h');
      service = UserService(
        users,
        admins,
        FakeDepartmentRepository(),
        FakePasswordHasher(),
      );
      manager = (await service.create(
        1,
        const CreateUserDto(name: 'M', email: 'm@x.io', password: 'pass-1234'),
      )).id;
    });

    test('creates with default permissions; never sets any', () async {
      final u = await service.create(
        1,
        const CreateUserDto(name: 'E', email: 'e@x.io', password: 'pass-1234'),
        actingUserId: manager,
      );
      expect(u.permissions, Permission.defaults);
      expect(
        () => service.create(
          1,
          const CreateUserDto(
            name: 'F',
            email: 'f@x.io',
            password: 'pass-1234',
            permissions: ['users.view'],
          ),
          actingUserId: manager,
        ),
        throwsA(isA<ForbiddenException>()),
      );
      expect(
        () => service.update(
          1,
          u.id,
          const UpdateUserDto(permissions: ['inbox']),
          actingUserId: manager,
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('cannot edit or delete themselves here', () async {
      expect(
        () => service.update(
          1,
          manager,
          const UpdateUserDto(name: 'Me'),
          actingUserId: manager,
        ),
        throwsA(isA<ForbiddenException>()),
      );
      expect(
        () => service.delete(1, manager, actingUserId: manager),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('the admin sets permissions', () async {
      final u = await service.update(
        1,
        manager,
        const UpdateUserDto(permissions: ['tasks.create', 'inbox']),
      );
      expect(u.permissions, {Permission.tasksCreate, Permission.inbox});
    });
  });
}
