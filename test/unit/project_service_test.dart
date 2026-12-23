import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/project/create_project_dto.dart';
import 'package:play_with_relic/src/dtos/project/update_project_dto.dart';
import 'package:play_with_relic/src/entities/project_enums.dart';
import 'package:play_with_relic/src/services/project_service.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';
import '../support/fake_department_repository.dart';
import '../support/fake_project_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository users;
  late FakeDepartmentRepository departments;
  late ProjectService service;
  const me = 1;
  const other = 2;
  const firstPage = (page: 1, pageSize: 20);
  const noFilter = (
    status: null,
    priority: null,
    departmentId: null,
    search: null,
  );

  setUp(() {
    users = FakeUserRepository();
    departments = FakeDepartmentRepository(users);
    service = ProjectService(
      FakeProjectRepository(),
      departments,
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

  test('create applies defaults and resolves department + lead', () async {
    final dept = await departments.create(name: 'Eng', adminId: me);
    final lead = await user(me, 'ada@x.io');
    final v = await service.create(
      me,
      CreateProjectDto(
        name: 'Apollo',
        description: '  ',
        startDate: '2026-01-10',
        dueDate: '2026-02-01',
        departmentId: dept.id,
        leadId: lead,
      ),
      by: testCaller,
    );
    expect(v.project.status, ProjectStatus.planning);
    expect(v.project.priority, ProjectPriority.medium);
    expect(v.project.description, isNull);
    expect(v.project.startDate, DateTime.utc(2026, 1, 10));
    expect(v.department?.name, 'Eng');
    expect(v.lead?.id, lead);
  });

  test('due date before start date is 422', () async {
    expect(
      () => service.create(
        me,
        const CreateProjectDto(
          name: 'A',
          startDate: '2026-03-02',
          dueDate: '2026-03-01',
        ),
        by: testCaller,
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => (e.details! as Map).keys,
          'fields',
          contains('dueDate'),
        ),
      ),
    );
  });

  test('another admin\'s department or lead is 422', () async {
    final theirDept = await departments.create(name: 'Ops', adminId: other);
    final theirUser = await user(other, 'bob@x.io');
    expect(
      () => service.create(
        me,
        CreateProjectDto(name: 'A', departmentId: theirDept.id),
        by: testCaller,
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => service.create(
        me,
        CreateProjectDto(name: 'A', leadId: theirUser),
        by: testCaller,
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('another admin\'s project is 404 everywhere', () async {
    final id = (await service.create(
      other,
      const CreateProjectDto(name: 'Theirs'),
      by: testCaller,
    )).project.id;
    expect(() => service.getById(me, id), throwsA(isA<NotFoundException>()));
    expect(
      () => service.update(
        me,
        id,
        const UpdateProjectDto(name: 'X'),
        by: testCaller,
      ),
      throwsA(isA<NotFoundException>()),
    );
    expect(() => service.delete(me, id), throwsA(isA<NotFoundException>()));
  });

  test('update: sent null clears, absent keeps, dates re-checked', () async {
    final dept = await departments.create(name: 'Eng', adminId: me);
    final id = (await service.create(
      me,
      CreateProjectDto(
        name: 'A',
        description: 'd',
        dueDate: '2026-05-01',
        departmentId: dept.id,
      ),
      by: testCaller,
    )).project.id;

    final v = await service.update(
      me,
      id,
      UpdateProjectDto.validated({'status': 'active', 'departmentId': null}),
      by: testCaller,
    );
    expect(v.project.status, ProjectStatus.active);
    expect(v.project.departmentId, isNull);
    expect(v.project.description, 'd');
    expect(v.project.dueDate, DateTime.utc(2026, 5, 1));

    expect(
      () => service.update(
        me,
        id,
        UpdateProjectDto.validated({'startDate': '2026-06-01'}),
        by: testCaller,
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('list filters, searches case-insensitively, newest first', () async {
    await service.create(
      me,
      const CreateProjectDto(name: 'Apollo'),
      by: testCaller,
    );
    await service.create(
      me,
      const CreateProjectDto(name: 'Gemini', status: ProjectStatus.active),
      by: testCaller,
    );
    await service.create(
      other,
      const CreateProjectDto(name: 'Apollo 2'),
      by: testCaller,
    );

    var page = await service.list(me, firstPage, noFilter);
    expect(page.items.map((v) => v.project.name), ['Gemini', 'Apollo']);

    page = await service.list(me, firstPage, (
      status: ProjectStatus.active,
      priority: null,
      departmentId: null,
      search: null,
    ));
    expect(page.items.map((v) => v.project.name), ['Gemini']);

    page = await service.list(me, firstPage, (
      status: null,
      priority: null,
      departmentId: null,
      search: ' APOL ',
    ));
    expect(page.total, 1);
  });

  group('schemas', () {
    test('rejects bad dates, enums and empty updates', () {
      for (final body in [
        {'name': 'A', 'startDate': '2026-02-30'},
        {'name': 'A', 'dueDate': '01/02/2026'},
        {'name': 'A', 'status': 'done'},
        {'name': '   '},
      ]) {
        expect(
          () => CreateProjectDto.validated(body),
          throwsA(isA<ValidationException>()),
          reason: '$body',
        );
      }
      expect(
        () => UpdateProjectDto.validated({}),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
