import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/department/create_department_dto.dart';
import 'package:play_with_relic/src/dtos/department/update_department_dto.dart';
import 'package:play_with_relic/src/services/department_service.dart';
import 'package:test/test.dart';

import '../support/fake_department_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository users;
  late FakeDepartmentRepository departments;
  late DepartmentService service;
  const me = 1;
  const other = 2;

  setUp(() {
    users = FakeUserRepository();
    departments = FakeDepartmentRepository(users);
    service = DepartmentService(departments);
  });

  const eng = CreateDepartmentDto(name: 'Engineering', description: 'Build');

  test('create, list (by name) with user counts', () async {
    final created = await service.create(me, eng);
    await service.create(me, const CreateDepartmentDto(name: 'Design'));
    await service.create(other, const CreateDepartmentDto(name: 'Ops'));
    await users.create(
      name: 'Ada',
      email: 'ada@x.io',
      passwordHash: 'h',
      adminId: me,
      departmentId: created.department.id,
    );

    final list = await service.list(me);
    expect(list.map((s) => s.department.name), ['Design', 'Engineering']);
    expect(list.map((s) => s.userCount), [0, 1]);
  });

  test('name must be unique per admin, not globally', () async {
    await service.create(me, eng);
    expect(() => service.create(me, eng), throwsA(isA<ConflictException>()));
    await service.create(other, eng); // fine
  });

  test('another admin\'s department is 404 everywhere', () async {
    final theirs = await service.create(other, eng);
    final id = theirs.department.id;
    expect(() => service.getById(me, id), throwsA(isA<NotFoundException>()));
    expect(
      () => service.update(me, id, const UpdateDepartmentDto(name: 'X')),
      throwsA(isA<NotFoundException>()),
    );
    expect(() => service.delete(me, id), throwsA(isA<NotFoundException>()));
  });

  test('update renames; description null clears, absent keeps', () async {
    final id = (await service.create(me, eng)).department.id;
    var updated = await service.update(
      me,
      id,
      UpdateDepartmentDto.validated({'name': ' R&D '}),
    );
    expect(updated.department.name, 'R&D');
    expect(updated.department.description, 'Build');

    updated = await service.update(
      me,
      id,
      UpdateDepartmentDto.validated({'description': null}),
    );
    expect(updated.department.description, isNull);
    expect(updated.department.updatedAt, isNotNull);
  });

  test('delete keeps its users, without a department', () async {
    final id = (await service.create(me, eng)).department.id;
    final u = await users.create(
      name: 'Ada',
      email: 'ada@x.io',
      passwordHash: 'h',
      adminId: me,
      departmentId: id,
    );
    await service.delete(me, id);
    expect((await users.findById(u.id))?.departmentId, isNull);
    expect(() => service.getById(me, id), throwsA(isA<NotFoundException>()));
  });

  group('validation', () {
    test('blank name and long description are rejected', () {
      expect(
        () => CreateDepartmentDto.validated({
          'name': '  ',
          'description': 'x' * 501,
        }),
        throwsA(
          isA<ValidationException>().having(
            (e) => (e.details as Map).keys,
            'fields',
            unorderedEquals(['name', 'description']),
          ),
        ),
      );
    });

    test('update needs at least one field', () {
      expect(
        () => UpdateDepartmentDto.validated({}),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
