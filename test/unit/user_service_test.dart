import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/user/create_user_dto.dart';
import 'package:play_with_relic/src/dtos/user/update_user_dto.dart';
import 'package:play_with_relic/src/services/user_service.dart';
import 'package:test/test.dart';

import '../support/fake_user_repository.dart';

void main() {
  late UserService service;

  setUp(() => service = UserService(FakeUserRepository()));

  test('creates and fetches a user', () async {
    final created = await service.create(
      const CreateUserDto(name: 'Ada', email: 'ada@example.com'),
    );
    final fetched = await service.getById(created.id);
    expect(fetched.email, 'ada@example.com');
  });

  test('rejects duplicate email with ConflictException', () async {
    const dto = CreateUserDto(name: 'Ada', email: 'ada@example.com');
    await service.create(dto);
    expect(() => service.create(dto), throwsA(isA<ConflictException>()));
  });

  test('update changes fields and sets updatedAt', () async {
    final u = await service.create(
      const CreateUserDto(name: 'Ada', email: 'ada@example.com'),
    );
    final updated = await service.update(
      u.id,
      const UpdateUserDto(name: 'Grace'),
    );
    expect(updated.name, 'Grace');
    expect(updated.updatedAt, isNotNull);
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
    test('normalizes input and strips unknown keys', () {
      final dto = CreateUserDto.validated({
        'name': ' Ada ',
        'email': 'ADA@x.io',
        'isAdmin': true,
      });
      expect(dto, const CreateUserDto(name: 'Ada', email: 'ada@x.io'));
    });

    test('reports one message per invalid field', () {
      expect(
        () => CreateUserDto.validated({'name': '   ', 'email': 'nope'}),
        failsOn(['name', 'email']),
      );
    });

    test('reports missing and wrongly-typed fields', () {
      expect(
        () => CreateUserDto.validated({'email': 42}),
        failsOn(['name', 'email']),
      );
    });
  });

  group('UpdateUserDto.validated', () {
    test('accepts a partial payload', () {
      expect(
        UpdateUserDto.validated({'name': 'Grace'}),
        const UpdateUserDto(name: 'Grace'),
      );
    });

    test('rejects an empty payload under "body"', () {
      expect(() => UpdateUserDto.validated({}), failsOn(['body']));
    });
  });
}
