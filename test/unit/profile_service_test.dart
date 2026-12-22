import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/auth/change_password_dto.dart';
import 'package:play_with_relic/src/dtos/auth/update_profile_dto.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/profile_service.dart';
import 'package:play_with_relic/src/services/session_service.dart';
import 'package:test/test.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_avatar_storage.dart';
import '../support/fake_password_hasher.dart';
import '../support/fake_session_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  const root = AccountRef(role: Role.admin, id: 1);
  const ada = AccountRef(role: Role.user, id: 1);
  final png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3];
  final jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 9, 9];

  late FakeAdminRepository admins;
  late FakeUserRepository users;
  late FakePasswordHasher hasher;
  late FakeSessionRepository sessions;
  late FakeAvatarStorage storage;
  late ProfileService service;

  setUp(() async {
    admins = FakeAdminRepository();
    users = FakeUserRepository();
    hasher = FakePasswordHasher();
    sessions = FakeSessionRepository();
    storage = FakeAvatarStorage();
    service = ProfileService(
      admins,
      users,
      hasher,
      storage,
      sessions: SessionService(sessions),
    );
    await admins.create(
      name: 'Root',
      email: 'root@x.io',
      passwordHash: hasher.hash('admin-pass'),
    );
    await users.create(
      name: 'Ada',
      email: 'ada@x.io',
      passwordHash: hasher.hash('secret123'),
      adminId: 1,
    );
  });

  group('updateProfile', () {
    test('renames a user and an admin; absent keys stay', () async {
      final user = await service.updateProfile(
        ada,
        const UpdateProfileDto(name: 'Ada L.'),
      );
      expect((user.name, user.email), ('Ada L.', 'ada@x.io'));
      expect(user.updatedAt, isNotNull);
      final admin = await service.updateProfile(
        root,
        const UpdateProfileDto(email: 'boss@x.io'),
      );
      expect(admin, isA<AdminAccount>());
      expect((admin.name, admin.email), ('Root', 'boss@x.io'));
    });

    test('409 when the email belongs to anyone else', () async {
      for (final (me, email) in [(ada, 'root@x.io'), (root, 'ada@x.io')]) {
        await expectLater(
          service.updateProfile(me, UpdateProfileDto(email: email)),
          throwsA(isA<ConflictException>()),
        );
      }
      // Keeping your own email is fine.
      await service.updateProfile(
        ada,
        const UpdateProfileDto(email: 'ada@x.io'),
      );
    });

    test('schema: needs a key, trims, lowercases', () {
      expect(
        () => UpdateProfileDto.validated({}),
        throwsA(isA<ValidationException>()),
      );
      final dto = UpdateProfileDto.validated({
        'name': '  Ada ',
        'email': 'ADA@X.IO',
      });
      expect((dto.name, dto.email), ('Ada', 'ada@x.io'));
    });
  });

  group('changePassword', () {
    Future<int> open(AccountRef a) async => (await sessions.create(
      account: a,
      expiresAt: DateTime.now().add(const Duration(days: 1)),
    )).id;

    test('stores the new hash and ends the other sessions', () async {
      final current = await open(ada);
      final other = await open(ada);
      final adminSession = await open(root);
      await service.changePassword(
        ada,
        current,
        const ChangePasswordDto(
          currentPassword: 'secret123',
          newPassword: 'better-pass',
        ),
      );
      expect(users.hashOf(1), 'hashed:better-pass');
      expect(sessions[current].revokedAt, isNull);
      expect(sessions[other].revokedAt, isNotNull);
      expect(sessions[adminSession].revokedAt, isNull);
    });

    test('works for admins too', () async {
      await service.changePassword(
        root,
        await open(root),
        const ChangePasswordDto(
          currentPassword: 'admin-pass',
          newPassword: 'admin-pass-2',
        ),
      );
      expect(admins.hashOf(1), 'hashed:admin-pass-2');
    });

    test('422 for a wrong or unchanged password', () async {
      final current = await open(ada);
      await expectLater(
        service.changePassword(
          ada,
          current,
          const ChangePasswordDto(
            currentPassword: 'nope',
            newPassword: 'better-pass',
          ),
        ),
        throwsA(
          isA<ValidationException>().having(
            (e) => (e.details as Map).keys,
            'fields',
            ['currentPassword'],
          ),
        ),
      );
      await expectLater(
        service.changePassword(
          ada,
          current,
          const ChangePasswordDto(
            currentPassword: 'secret123',
            newPassword: 'secret123',
          ),
        ),
        throwsA(
          isA<ValidationException>().having(
            (e) => (e.details as Map).keys,
            'fields',
            ['newPassword'],
          ),
        ),
      );
      expect(users.hashOf(1), 'hashed:secret123');
    });

    test('schema: new password needs 8 chars', () {
      expect(
        () => ChangePasswordDto.validated({
          'currentPassword': 'x',
          'newPassword': 'short',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('avatar', () {
    test('set replaces the old file, remove deletes it', () async {
      final first = await service.setAvatar(ada, png);
      expect(first.avatar, endsWith('.png'));
      expect(storage.files.keys, [first.avatar]);

      final second = await service.setAvatar(ada, jpeg);
      expect(second.avatar, endsWith('.jpg'));
      expect(storage.files.keys, [second.avatar]); // old one deleted

      final file = await service.avatar(second.avatar!);
      expect(file.bytes, jpeg);

      final removed = await service.removeAvatar(ada);
      expect(removed.avatar, isNull);
      expect(storage.files, isEmpty);
      expect(
        () => service.avatar(second.avatar!),
        throwsA(isA<NotFoundException>()),
      );
      // Removing again is fine.
      expect((await service.removeAvatar(ada)).avatar, isNull);
    });

    test('422 for a non-image or a too large file', () async {
      expect(
        () => service.setAvatar(root, 'GIF? no, text'.codeUnits),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => service.setAvatar(root, [
          ...png,
          ...List.filled(ProfileService.maxAvatarBytes, 0),
        ]),
        throwsA(isA<ValidationException>()),
      );
      expect(storage.files, isEmpty);
    });
  });
}
