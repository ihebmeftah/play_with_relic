import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/user/create_user_dto.dart';
import 'package:play_with_relic/src/dtos/user/update_user_dto.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/user_service.dart';
import 'package:test/test.dart';

import '../support/fake_password_hasher.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository repo;
  late UserService service;

  setUp(() {
    repo = FakeUserRepository();
    service = UserService(repo, FakePasswordHasher());
  });

  const ada = CreateUserDto(
    name: 'Ada',
    email: 'ada@example.com',
    password: 'secret123',
  );
  const boss = CreateUserDto(
    name: 'Boss',
    email: 'boss@example.com',
    password: 'secret123',
    role: Role.admin,
  );

  test('creates a user with a hashed password and role user', () async {
    final created = await service.create(ada);
    expect(created.role, Role.user);
    expect(repo.hashOf(created.id), 'hashed:secret123');
    expect((await service.getById(created.id)).email, 'ada@example.com');
  });

  test('creates an admin when role is given', () async {
    expect((await service.create(boss)).role, Role.admin);
  });

  test('rejects duplicate email with ConflictException', () async {
    await service.create(ada);
    expect(() => service.create(ada), throwsA(isA<ConflictException>()));
  });

  test('update changes fields and sets updatedAt', () async {
    final u = await service.create(ada);
    final updated = await service.update(
      u.id,
      const UpdateUserDto(name: 'Grace'),
    );
    expect(updated.name, 'Grace');
    expect(updated.updatedAt, isNotNull);
    expect(repo.hashOf(u.id), 'hashed:secret123'); // password untouched
  });

  test('update re-hashes a new password and can change the role', () async {
    final u = await service.create(ada);
    final updated = await service.update(
      u.id,
      const UpdateUserDto(password: 'new-pass-1', role: Role.admin),
    );
    expect(updated.role, Role.admin);
    expect(repo.hashOf(u.id), 'hashed:new-pass-1');
  });

  test('the last admin cannot be demoted or deleted', () async {
    final admin = await service.create(boss);
    expect(
      () => service.update(admin.id, const UpdateUserDto(role: Role.user)),
      throwsA(isA<ConflictException>()),
    );
    expect(() => service.delete(admin.id), throwsA(isA<ConflictException>()));
  });

  test('an admin can be removed while another admin remains', () async {
    final first = await service.create(boss);
    await service.create(
      const CreateUserDto(
        name: 'Second',
        email: 'second@example.com',
        password: 'secret123',
        role: Role.admin,
      ),
    );
    await service.delete(first.id);
    expect(() => service.getById(first.id), throwsA(isA<NotFoundException>()));
  });

  test('missing user throws NotFoundException', () {
    expect(() => service.getById(99), throwsA(isA<NotFoundException>()));
    expect(() => service.delete(99), throwsA(isA<NotFoundException>()));
  });

  Matcher failsOn(List<String> fields) => throwsA(
    isA<ValidationException>().having(
      (e) => (e.details as Map).keys,
      'invalid fields',
      unorderedEquals(fields),
    ),
  );

  group('CreateUserDto.validated', () {
    test('normalizes input, defaults role, strips unknown keys', () {
      final dto = CreateUserDto.validated({
        'name': ' Ada ',
        'email': 'ADA@x.io',
        'password': 'secret123',
        'isAdmin': true,
      });
      expect(
        dto,
        const CreateUserDto(
          name: 'Ada',
          email: 'ada@x.io',
          password: 'secret123',
        ),
      );
    });

    test('accepts an explicit role', () {
      final dto = CreateUserDto.validated({
        'name': 'Boss',
        'email': 'boss@x.io',
        'password': 'secret123',
        'role': 'admin',
      });
      expect(dto.role, Role.admin);
    });

    test('reports one message per invalid field', () {
      expect(
        () => CreateUserDto.validated({
          'name': '   ',
          'email': 'nope',
          'password': 'short',
          'role': 'root',
        }),
        failsOn(['name', 'email', 'password', 'role']),
      );
    });

    test('reports missing and wrongly-typed fields', () {
      expect(
        () => CreateUserDto.validated({'email': 42}),
        failsOn(['name', 'email', 'password']),
      );
    });

    test('rejects passwords longer than 72 characters', () {
      expect(
        () => CreateUserDto.validated({
          'name': 'Ada',
          'email': 'ada@x.io',
          'password': 'x' * 73,
        }),
        failsOn(['password']),
      );
    });
  });

  group('UpdateUserDto.validated', () {
    test('accepts a partial payload', () {
      expect(
        UpdateUserDto.validated({'name': 'Grace'}),
        const UpdateUserDto(name: 'Grace'),
      );
      expect(
        UpdateUserDto.validated({'role': 'admin'}),
        const UpdateUserDto(role: Role.admin),
      );
    });

    test('rejects an empty payload under "body"', () {
      expect(() => UpdateUserDto.validated({}), failsOn(['body']));
    });
  });
}
