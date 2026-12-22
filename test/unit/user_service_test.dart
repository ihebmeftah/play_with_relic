import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/user/create_user_dto.dart';
import 'package:play_with_relic/src/dtos/user/update_user_dto.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/realtime_event.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:play_with_relic/src/services/user_service.dart';
import 'package:test/test.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_department_repository.dart';
import '../support/fake_password_hasher.dart';
import '../support/fake_refresh_token_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository users;
  late FakeAdminRepository admins;
  late FakeDepartmentRepository departments;
  late UserService service;
  late FakeRefreshTokenRepository refreshTokens;
  late _Recorder realtime;
  const me = 1; // the calling admin
  const other = 2; // another admin

  setUp(() async {
    users = FakeUserRepository();
    admins = FakeAdminRepository();
    departments = FakeDepartmentRepository(users);
    refreshTokens = FakeRefreshTokenRepository();
    realtime = _Recorder();
    service = UserService(
      users,
      admins,
      departments,
      FakePasswordHasher(),
      refreshTokens: refreshTokens,
      publisher: realtime,
      presence: realtime,
    );
    await admins.create(name: 'Me', email: 'me@x.io', passwordHash: 'h');
    await admins.create(name: 'Other', email: 'other@x.io', passwordHash: 'h');
  });

  const ada = CreateUserDto(
    name: 'Ada',
    email: 'ada@example.com',
    password: 'secret123',
  );

  test('creates a user owned by the caller, with a hashed password', () async {
    final created = await service.create(me, ada);
    expect(created.adminId, me);
    expect(users.hashOf(created.id), 'hashed:secret123');
    expect((await service.getById(me, created.id)).email, 'ada@example.com');
  });

  test('list returns only the caller\'s users', () async {
    await service.create(me, ada);
    await service.create(
      other,
      const CreateUserDto(name: 'B', email: 'b@x.io', password: 'secret123'),
    );
    final page = await service.list(me, (page: 1, pageSize: 20));
    expect(page.items.map((u) => u.email), ['ada@example.com']);
    expect(page.total, 1);
  });

  test('list paginates and reports the total', () async {
    for (var i = 1; i <= 5; i++) {
      await service.create(
        me,
        CreateUserDto(name: 'U$i', email: 'u$i@x.io', password: 'secret123'),
      );
    }
    final page = await service.list(me, (page: 2, pageSize: 2));
    expect(page.items.map((u) => u.name), ['U3', 'U4']);
    expect((page.total, page.totalPages), (5, 3));
  });

  group('department', () {
    test('create and update set it; null on update removes it', () async {
      final dept = await departments.create(name: 'Eng', adminId: me);
      final u = await service.create(me, ada.copyWith(departmentId: dept.id));
      expect(u.departmentId, dept.id);

      final renamed = await service.update(
        me,
        u.id,
        UpdateUserDto.validated({'name': 'Grace'}),
      );
      expect(renamed.departmentId, dept.id); // absent → unchanged

      final cleared = await service.update(
        me,
        u.id,
        UpdateUserDto.validated({'departmentId': null}),
      );
      expect(cleared.departmentId, isNull);
    });

    test('another admin\'s department → 422 on departmentId', () async {
      final theirs = await departments.create(name: 'Ops', adminId: other);
      expect(
        () => service.create(me, ada.copyWith(departmentId: theirs.id)),
        throwsA(
          isA<ValidationException>().having(
            (e) => (e.details as Map).keys,
            'fields',
            ['departmentId'],
          ),
        ),
      );
    });

    test('list can filter by department', () async {
      final dept = await departments.create(name: 'Eng', adminId: me);
      await service.create(me, ada.copyWith(departmentId: dept.id));
      await service.create(
        me,
        const CreateUserDto(name: 'B', email: 'b@x.io', password: 'secret123'),
      );
      final page = await service.list(me, (
        page: 1,
        pageSize: 20,
      ), departmentId: dept.id);
      expect(page.items.map((u) => u.email), ['ada@example.com']);
    });
  });

  test('another admin\'s user is 404 for read, update and delete', () async {
    final u = await service.create(other, ada);
    expect(() => service.getById(me, u.id), throwsA(isA<NotFoundException>()));
    expect(
      () => service.update(me, u.id, const UpdateUserDto(name: 'X')),
      throwsA(isA<NotFoundException>()),
    );
    expect(() => service.delete(me, u.id), throwsA(isA<NotFoundException>()));
    expect(await users.findById(u.id), isNotNull);
  });

  test('rejects an email used by a user or an admin', () async {
    await service.create(me, ada);
    expect(() => service.create(me, ada), throwsA(isA<ConflictException>()));
    expect(
      () => service.create(me, ada.copyWith(email: 'other@x.io')),
      throwsA(isA<ConflictException>()),
    );
  });

  test('update changes fields and sets updatedAt', () async {
    final u = await service.create(me, ada);
    final updated = await service.update(
      me,
      u.id,
      const UpdateUserDto(name: 'Grace'),
    );
    expect(updated.name, 'Grace');
    expect(updated.updatedAt, isNotNull);
    expect(users.hashOf(u.id), 'hashed:secret123'); // password untouched
  });

  test('update re-hashes a new password', () async {
    final u = await service.create(me, ada);
    await service.update(me, u.id, const UpdateUserDto(password: 'new-pass-1'));
    expect(users.hashOf(u.id), 'hashed:new-pass-1');
  });

  test('delete removes the user', () async {
    final u = await service.create(me, ada);
    await service.delete(me, u.id);
    expect(() => service.getById(me, u.id), throwsA(isA<NotFoundException>()));
  });

  test('missing user throws NotFoundException', () {
    expect(() => service.getById(me, 99), throwsA(isA<NotFoundException>()));
    expect(() => service.delete(me, 99), throwsA(isA<NotFoundException>()));
  });

  Matcher failsOn(List<String> fields) => throwsA(
    isA<ValidationException>().having(
      (e) => (e.details as Map).keys,
      'invalid fields',
      unorderedEquals(fields),
    ),
  );

  group('CreateUserDto.validated', () {
    test('normalizes input and strips unknown keys (incl. role)', () {
      final dto = CreateUserDto.validated({
        'name': ' Ada ',
        'email': 'ADA@x.io',
        'password': 'secret123',
        'role': 'admin',
        'adminId': 5,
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

    test('reports one message per invalid field', () {
      expect(
        () => CreateUserDto.validated({
          'name': '   ',
          'email': 'nope',
          'password': 'short',
        }),
        failsOn(['name', 'email', 'password']),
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
    });

    test('rejects an empty payload under "body"', () {
      expect(() => UpdateUserDto.validated({}), failsOn(['body']));
      expect(
        () => UpdateUserDto.validated({'role': 'admin'}),
        failsOn(['body']),
      );
    });
  });

  test('deactivating revokes sessions and kicks sockets; once', () async {
    final user = await service.create(me, ada);
    await refreshTokens.create(
      tokenHash: 'h1',
      role: Role.user,
      accountId: user.id,
      sessionId: 1,
      expiresAt: DateTime.now().add(const Duration(days: 1)),
    );

    final off = await service.update(
      me,
      user.id,
      const UpdateUserDto(isActive: false),
    );
    expect(off.isActive, isFalse);
    expect(refreshTokens.all.single.revokedAt, isNotNull);
    expect(
      (realtime.events.single as AccountDeactivated).account,
      AccountRef(role: Role.user, id: user.id),
    );

    // Already inactive, or reactivating: nothing more to kick.
    await service.update(me, user.id, const UpdateUserDto(name: 'Ada L'));
    final on = await service.update(
      me,
      user.id,
      const UpdateUserDto(isActive: true),
    );
    expect(on.isActive, isTrue);
    // Kicked once; the later edits only tell the app to reload the account.
    expect(realtime.events.whereType<AccountDeactivated>(), hasLength(1));
    expect(realtime.events.last, isA<AccountUpdated>());
  });

  test('isOnline asks the presence registry', () async {
    final user = await service.create(me, ada);
    expect(service.isOnline(user.id), isFalse);
    realtime.online.add(AccountRef(role: Role.user, id: user.id));
    expect(service.isOnline(user.id), isTrue);
  });

  test('isActive must be a boolean', () {
    expect(
      () => UpdateUserDto.validated({'isActive': 'no'}),
      throwsA(isA<ValidationException>()),
    );
    expect(UpdateUserDto.validated({'isActive': false}).isActive, isFalse);
  });
}

class _Recorder implements RealtimePublisher, PresenceRegistry {
  final events = <RealtimeEvent>[];
  final online = <AccountRef>{};

  @override
  void publish(RealtimeEvent event) => events.add(event);

  @override
  bool isOnline(AccountRef account) => online.contains(account);

  @override
  Set<int> onlineSessions(AccountRef account) => const {};
}
