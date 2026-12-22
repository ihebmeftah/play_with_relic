import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/security/refresh_token_codec.dart';
import 'package:play_with_relic/src/core/security/token_service.dart';
import 'package:play_with_relic/src/dtos/auth/login_dto.dart';
import 'package:play_with_relic/src/dtos/auth/register_dto.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/realtime_event.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/auth_service.dart';
import 'package:play_with_relic/src/services/geo_locator.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:test/test.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_password_hasher.dart';
import '../support/fake_refresh_token_repository.dart';
import '../support/fake_session_repository.dart';
import '../support/fake_user_repository.dart';

void main() {
  late FakeAdminRepository admins;
  late FakeUserRepository users;
  late FakePasswordHasher hasher;
  late JwtTokenService tokens;
  late FakeRefreshTokenRepository refreshTokens;
  late FakeSessionRepository sessions;
  late _Publisher publisher;
  late AuthService service;

  setUp(() {
    admins = FakeAdminRepository();
    users = FakeUserRepository();
    hasher = FakePasswordHasher();
    tokens = JwtTokenService(
      secret: 'test-secret-test-secret-test-secret!',
      ttl: const Duration(minutes: 5),
    );
    refreshTokens = FakeRefreshTokenRepository();
    sessions = FakeSessionRepository();
    publisher = _Publisher();
    service = AuthService(
      admins,
      users,
      hasher,
      tokens,
      refreshTokens: refreshTokens,
      sessions: sessions,
      geo: const _MapGeo({'8.8.8.8': 'Mountain View, United States'}),
      publisher: publisher,
      refreshCodec: SecureRefreshTokenCodec(),
      refreshTtl: const Duration(days: 30),
    );
  });

  Future<void> seedAdmin() => admins.create(
    name: 'Root',
    email: 'root@x.io',
    passwordHash: hasher.hash('admin-pass'),
  );

  Future<void> seedUser() => users.create(
    name: 'Ada',
    email: 'ada@x.io',
    passwordHash: hasher.hash('secret123'),
    adminId: 1,
  );

  group('login', () {
    test('a user gets a token with role user', () async {
      await seedUser();
      final result = await service.login(
        const LoginDto(email: 'ada@x.io', password: 'secret123'),
      );
      expect(result.account, isA<UserAccount>());
      expect(result.account.email, 'ada@x.io');
      final claims = tokens.verify(result.token.token);
      expect(claims.id, result.account.id);
      expect(claims.role, Role.user);
      expect(result.token.expiresIn, const Duration(minutes: 5));
      expect(result.refresh.token, isNotEmpty);
      expect(result.refresh.expiresIn, const Duration(days: 30));
      final stored = refreshTokens.all.single;
      expect((stored.role, stored.accountId), (Role.user, result.account.id));
    });

    test('an admin gets a token with role admin', () async {
      await seedAdmin();
      final result = await service.login(
        const LoginDto(email: 'root@x.io', password: 'admin-pass'),
      );
      expect(result.account, isA<AdminAccount>());
      expect(tokens.verify(result.token.token).role, Role.admin);
    });

    test('wrong password → 401 with a generic message', () async {
      await seedUser();
      expect(
        () =>
            service.login(const LoginDto(email: 'ada@x.io', password: 'nope')),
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
  });

  group('registerAdmin', () {
    const dto = RegisterDto(
      name: 'Grace',
      email: 'grace@x.io',
      password: 'grace-pass',
    );

    test('creates an admin and signs them in', () async {
      final result = await service.registerAdmin(dto);
      expect(result.account, isA<AdminAccount>());
      expect(admins.hashOf(result.account.id), 'hashed:grace-pass');
      expect(tokens.verify(result.token.token).role, Role.admin);
    });

    test('409 when the email belongs to an admin or a user', () async {
      await service.registerAdmin(dto);
      expect(
        () => service.registerAdmin(dto),
        throwsA(isA<ConflictException>()),
      );
      await seedUser();
      expect(
        () => service.registerAdmin(dto.copyWith(email: 'ada@x.io')),
        throwsA(isA<ConflictException>()),
      );
    });
  });

  group('refresh', () {
    Future<String> loginUser() async {
      await seedUser();
      final r = await service.login(
        const LoginDto(email: 'ada@x.io', password: 'secret123'),
      );
      return r.refresh.token;
    }

    test('returns a new pair and rotates the refresh token', () async {
      final first = await loginUser();
      final result = await service.refresh(first);
      expect(result.account.email, 'ada@x.io');
      expect(tokens.verify(result.token.token).role, Role.user);
      expect(result.refresh.token, isNot(first));
      // The old one is single-use; the new one works.
      expect(
        () => service.refresh(first),
        throwsA(isA<UnauthorizedException>()),
      );
      expect((await service.refresh(result.refresh.token)).account.id, 1);
    });

    test('keeps the role: an admin refresh gives an admin token', () async {
      await seedAdmin();
      final login = await service.login(
        const LoginDto(email: 'root@x.io', password: 'admin-pass'),
      );
      final result = await service.refresh(login.refresh.token);
      expect(result.account, isA<AdminAccount>());
      expect(tokens.verify(result.token.token).role, Role.admin);
    });

    test('unknown token → 401 Invalid refresh token', () {
      expect(
        () => service.refresh('nope'),
        throwsA(
          isA<UnauthorizedException>().having(
            (e) => e.message,
            'message',
            'Invalid refresh token',
          ),
        ),
      );
    });

    test('expired token → 401 Refresh token expired', () async {
      final token = await loginUser();
      refreshTokens.setExpiry(1, DateTime.now());
      expect(
        () => service.refresh(token),
        throwsA(
          isA<UnauthorizedException>().having(
            (e) => e.message,
            'message',
            'Refresh token expired',
          ),
        ),
      );
    });

    test('deleted account → 401', () async {
      final token = await loginUser();
      await users.delete(1);
      expect(
        () => service.refresh(token),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('logout revokes the token; twice is fine', () async {
      final token = await loginUser();
      await service.logout(token);
      await service.logout(token);
      await service.logout('unknown');
      expect(
        () => service.refresh(token),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  test('me looks in the table named by the role, 401 if deleted', () async {
    await seedAdmin();
    await seedUser();
    // Same id 1 in both tables: the role decides which one is meant.
    final asUser = await service.me((
      id: 1,
      email: 'ada@x.io',
      role: Role.user,
      sessionId: null,
    ));
    expect(asUser.name, 'Ada');
    final asAdmin = await service.me((
      id: 1,
      email: 'root@x.io',
      role: Role.admin,
      sessionId: null,
    ));
    expect(asAdmin.name, 'Root');

    await users.delete(1);
    expect(
      () => service.me((
        id: 1,
        email: 'ada@x.io',
        role: Role.user,
        sessionId: null,
      )),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  group('ensureAdmin', () {
    test('creates the first admin', () async {
      final admin = await service.ensureAdmin(
        email: ' Root@X.io ',
        password: 'admin-pass',
        name: 'Root',
      );
      expect(admin!.email, 'root@x.io');
      expect(admins.hashOf(admin.id), 'hashed:admin-pass');
    });

    test('does nothing when an admin already exists', () async {
      await service.ensureAdmin(email: 'a@x.io', password: 'p', name: 'A');
      expect(
        await service.ensureAdmin(email: 'b@x.io', password: 'p', name: 'B'),
        isNull,
      );
      expect(await admins.count(), 1);
    });

    test('409 when the email belongs to a user', () async {
      await seedUser();
      expect(
        () => service.ensureAdmin(email: 'ada@x.io', password: 'p', name: 'A'),
        throwsA(isA<ConflictException>()),
      );
    });
  });

  group('deactivated users', () {
    Future<void> deactivate() async {
      final user = (await users.findByEmail('ada@x.io'))!;
      await users.update(user.copyWith(isActive: false));
    }

    test('login is 403 (only with the right password)', () async {
      await seedUser();
      await deactivate();
      expect(
        () => service.login(
          const LoginDto(email: 'ada@x.io', password: 'wrong-pass'),
        ),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(
        () => service.login(
          const LoginDto(email: 'ada@x.io', password: 'secret123'),
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('refresh, me and ensureActive are 401', () async {
      await seedUser();
      final signedIn = await service.login(
        const LoginDto(email: 'ada@x.io', password: 'secret123'),
      );
      final claims = tokens.verify(signedIn.token.token);
      await deactivate();
      expect(
        () => service.refresh(signedIn.refresh.token),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(() => service.me(claims), throwsA(isA<UnauthorizedException>()));
      expect(
        () => service.ensureActive(claims),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('sessions', () {
    const chromeMac =
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

    Future<SignedIn> loginUser({String ip = '8.8.8.8'}) async {
      if (await users.findById(1) == null) await seedUser();
      return service.login(
        const LoginDto(email: 'ada@x.io', password: 'secret123'),
        client: (userAgent: chromeMac, ipAddress: ip),
      );
    }

    test('login opens a session with device, IP and location', () async {
      final result = await loginUser();
      final session = sessions.all.single;
      expect(session.account, const AccountRef(role: Role.user, id: 1));
      expect(session.userAgent, chromeMac);
      expect(session.ipAddress, '8.8.8.8');
      expect(session.location, 'Mountain View, United States');
      expect(tokens.verify(result.token.token).sessionId, session.id);
      expect(refreshTokens.all.single.sessionId, session.id);
      final event = publisher.events.single as SessionsChanged;
      expect(event.reason, SessionsChangeReason.created);
      expect(event.device, 'Chrome on macOS');
      expect(event.location, 'Mountain View, United States');
    });

    test('each login is its own session', () async {
      await loginUser();
      await loginUser(ip: '10.0.0.2');
      expect(sessions.all, hasLength(2));
      expect(sessions[2].location, localNetworkLabel);
    });

    test('refresh stays in the session and follows a new IP', () async {
      final login = await loginUser();
      final result = await service.refresh(
        login.refresh.token,
        client: (userAgent: chromeMac, ipAddress: '10.1.2.3'),
      );
      expect(sessions.all, hasLength(1));
      expect(tokens.verify(result.token.token).sessionId, 1);
      expect(sessions[1].ipAddress, '10.1.2.3');
      expect(sessions[1].location, localNetworkLabel);
    });

    test('refresh fails once the session was ended', () async {
      final login = await loginUser();
      await sessions.revoke(1);
      expect(
        () => service.refresh(login.refresh.token),
        throwsA(isA<SessionEndedException>()),
      );
    });

    test('logout ends the session and tells the other devices', () async {
      final login = await loginUser();
      publisher.events.clear();
      await service.logout(login.refresh.token);
      expect(sessions[1].revokedAt, isNotNull);
      expect(
        (publisher.events.single as SessionsChanged).reason,
        SessionsChangeReason.revoked,
      );
    });

    group('ensureActive', () {
      test('passes for a live session and records activity', () async {
        final login = await loginUser();
        sessions.put(sessions[1].copyWith(lastActiveAt: DateTime(2020)));
        await service.ensureActive(tokens.verify(login.token.token));
        expect(sessions[1].lastActiveAt.year, greaterThan(2020));
      });

      test('401 for an ended session', () async {
        final login = await loginUser();
        await sessions.revoke(1);
        expect(
          () => service.ensureActive(tokens.verify(login.token.token)),
          throwsA(isA<SessionEndedException>()),
        );
      });

      test('401 for a token without a session', () async {
        await seedUser();
        expect(
          () => service.ensureActive((
            id: 1,
            email: 'ada@x.io',
            role: Role.user,
            sessionId: null,
          )),
          throwsA(isA<SessionEndedException>()),
        );
      });

      test("401 for another account's session", () async {
        await loginUser();
        await seedAdmin();
        expect(
          () => service.ensureActive((
            id: 1,
            email: 'root@x.io',
            role: Role.admin,
            sessionId: 1,
          )),
          throwsA(isA<SessionEndedException>()),
        );
      });
    });
  });
}

class _Publisher implements RealtimePublisher {
  final events = <RealtimeEvent>[];

  @override
  void publish(RealtimeEvent event) => events.add(event);
}

class _MapGeo implements GeoLocator {
  const _MapGeo(this.places);

  final Map<String, String> places;

  @override
  Future<String?> locate(String ipAddress) async =>
      places[ipAddress] ?? const LocalOnlyGeoLocator().locate(ipAddress);
}
