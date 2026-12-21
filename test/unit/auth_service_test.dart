import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/security/token_service.dart';
import 'package:play_with_relic/src/dtos/auth/login_dto.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/auth_service.dart';
import 'package:test/test.dart';

import '../support/fake_password_hasher.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeUserRepository repo;
  late FakePasswordHasher hasher;
  late JwtTokenService tokens;
  late AuthService service;

  setUp(() {
    repo = FakeUserRepository();
    hasher = FakePasswordHasher();
    tokens = JwtTokenService(
      secret: 'test-secret-test-secret-test-secret!',
      ttl: const Duration(minutes: 5),
    );
    service = AuthService(repo, hasher, tokens);
  });

  Future<void> seedUser() => repo.create(
    name: 'Ada',
    email: 'ada@x.io',
    passwordHash: hasher.hash('secret123'),
    role: Role.user,
  );

  test('login returns the user and a token carrying id + role', () async {
    await seedUser();
    final result = await service.login(
      const LoginDto(email: 'ada@x.io', password: 'secret123'),
    );
    expect(result.user.email, 'ada@x.io');
    final claims = tokens.verify(result.token.token);
    expect(claims.userId, result.user.id);
    expect(claims.role, Role.user);
    expect(result.token.expiresIn, const Duration(minutes: 5));
  });

  test('wrong password → 401 with a generic message', () async {
    await seedUser();
    expect(
      () => service.login(const LoginDto(email: 'ada@x.io', password: 'nope')),
      throwsA(
        isA<UnauthorizedException>().having(
          (e) => e.message,
          'message',
          'Invalid email or password',
        ),
      ),
    );
  });

  test('unknown email → same 401, still runs a hash check', () async {
    await expectLater(
      service.login(const LoginDto(email: 'who@x.io', password: 'secret123')),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(hasher.verifyCalls, 1); // timing equalizer
  });

  test('me returns the user behind the claims, 401 if deleted', () async {
    await seedUser();
    final claims = (userId: 1, email: 'ada@x.io', role: Role.user);
    expect((await service.me(claims)).name, 'Ada');
    await repo.delete(1);
    expect(() => service.me(claims), throwsA(isA<UnauthorizedException>()));
  });

  group('ensureAdmin', () {
    test('creates the first admin', () async {
      final admin = await service.ensureAdmin(
        email: ' Root@X.io ',
        password: 'admin-pass',
        name: 'Root',
      );
      expect(admin!.role, Role.admin);
      expect(admin.email, 'root@x.io');
      expect(repo.hashOf(admin.id), 'hashed:admin-pass');
    });

    test('does nothing when an admin already exists', () async {
      await service.ensureAdmin(email: 'a@x.io', password: 'p', name: 'A');
      expect(
        await service.ensureAdmin(email: 'b@x.io', password: 'p', name: 'B'),
        isNull,
      );
      expect(await repo.countByRole(Role.admin), 1);
    });

    test('promotes an existing user with that email', () async {
      await seedUser();
      final admin = await service.ensureAdmin(
        email: 'ada@x.io',
        password: 'ignored',
        name: 'Ada',
      );
      expect(admin!.role, Role.admin);
      expect(repo.hashOf(admin.id), 'hashed:secret123'); // unchanged
    });
  });
}
