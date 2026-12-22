import 'package:play_with_relic/src/core/cache/cache_versions.dart';
import 'package:play_with_relic/src/core/cache/key_value_store.dart';
import 'package:play_with_relic/src/core/cache/rate_limiter.dart';
import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/geo/cached_geo_locator.dart';
import 'package:play_with_relic/src/core/security/refresh_token_codec.dart';
import 'package:play_with_relic/src/core/security/token_service.dart';
import 'package:play_with_relic/src/dtos/auth/login_dto.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/permission.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/repositories/cached/cached_account_repositories.dart';
import 'package:play_with_relic/src/repositories/cached/cached_session_repository.dart';
import 'package:play_with_relic/src/services/auth_service.dart';
import 'package:play_with_relic/src/services/geo_locator.dart';
import 'package:test/test.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_password_hasher.dart';
import '../support/fake_refresh_token_repository.dart';
import '../support/fake_session_repository.dart';
import '../support/fake_user_repository.dart';

class _CountingGeo implements GeoLocator {
  var calls = 0;
  @override
  Future<String?> locate(String ipAddress) async {
    calls++;
    return ipAddress == '8.8.8.8' ? 'Mountain View' : null;
  }
}

void main() {
  var now = DateTime.utc(2026, 12, 22, 10);
  late MemoryKeyValueStore store;

  setUp(() {
    now = DateTime.utc(2026, 12, 22, 10);
    store = MemoryKeyValueStore(now: () => now);
  });

  group('MemoryKeyValueStore', () {
    test('values expire; a counter keeps its first expiry', () async {
      await store.set('a', '1', ttl: const Duration(seconds: 10));
      expect(await store.get('a'), '1');
      expect(await store.increment('n', ttl: const Duration(minutes: 1)), 1);
      now = now.add(const Duration(seconds: 30));
      expect(await store.increment('n', ttl: const Duration(minutes: 1)), 2);
      expect(await store.get('a'), isNull);
      expect(await store.timeToLive('n'), const Duration(seconds: 30));
      now = now.add(const Duration(seconds: 30));
      expect(await store.get('n'), isNull);
      await store.set('b', 'x');
      await store.delete(['b']);
      expect(store.keys, isEmpty);
    });
  });

  group('RateLimiter', () {
    test('allows the limit, then 429 until the window ends', () async {
      final limiter = RateLimiter(store);
      const rule = (limit: 2, window: Duration(minutes: 1));
      await limiter.hit('x', rule);
      await limiter.hit('x', rule);
      now = now.add(const Duration(seconds: 20));
      await expectLater(
        limiter.hit('x', rule),
        throwsA(
          isA<TooManyRequestsException>().having(
            (e) => e.retryAfterSeconds,
            'retryAfter',
            40,
          ),
        ),
      );
      now = now.add(const Duration(seconds: 40));
      await limiter.hit('x', rule);
    });
  });

  test('CacheVersions bump', () async {
    final versions = CacheVersions(store);
    expect(await versions.current('ws:1'), '0');
    await versions.bump('ws:1');
    expect(await versions.current('ws:1'), '1');
    expect(await versions.current('ws:2'), '0');
  });

  group('CachedSessionRepository', () {
    test('serves reads from the cache; writes drop the copy', () async {
      final inner = FakeSessionRepository();
      final repo = CachedSessionRepository(inner, store);
      const me = AccountRef(role: Role.user, id: 3);
      final s = await repo.create(
        account: me,
        ipAddress: '1.2.3.4',
        expiresAt: now.add(const Duration(days: 1)),
      );
      await repo.findById(s.id);
      expect(store.keys, contains(CachedSessionRepository.key(s.id)));
      final cached = (await repo.findById(s.id))!; // from the cache
      expect(
        cached.copyWith(createdAt: s.createdAt, lastActiveAt: s.lastActiveAt),
        s,
      );
      expect(cached.createdAt.isAtSameMomentAs(s.createdAt), isTrue);

      expect(await repo.revoke(s.id), isTrue);
      expect(store.keys, isNot(contains(CachedSessionRepository.key(s.id))));
      expect((await repo.findById(s.id))!.revokedAt, isNotNull);

      final s2 = await repo.create(
        account: me,
        expiresAt: now.add(const Duration(days: 1)),
      );
      await repo.findById(s2.id);
      expect(await repo.revokeAll(me), [s2.id]);
      expect(store.keys, isNot(contains(CachedSessionRepository.key(s2.id))));
    });
  });

  group('CachedUserRepository', () {
    test(
      'cached reads for auth; writes invalidate + bump the workspace',
      () async {
        final inner = FakeUserRepository();
        final repo = CachedUserRepository(inner, store);
        final versions = CacheVersions(store);
        final u = await repo.create(
          name: 'Ada',
          email: 'ada@x.io',
          passwordHash: 'h',
          adminId: 1,
          permissions: {Permission.inbox, Permission.tasksCreate},
        );
        expect(await versions.current('ws:1'), '1');

        final auth = repo.withCachedReads();
        expect(await auth.findById(u.id), u);
        expect(store.keys, contains(CachedUserRepository.key(u.id)));
        final cached = (await auth.findById(u.id))!; // from the cache
        expect(cached.copyWith(createdAt: u.createdAt), u);
        expect(cached.createdAt.isAtSameMomentAs(u.createdAt), isTrue);

        await repo.update(u.copyWith(isActive: false));
        expect(store.keys, isNot(contains(CachedUserRepository.key(u.id))));
        expect((await auth.findById(u.id))!.isActive, isFalse);
        expect(await versions.current('ws:1'), '2');

        await repo.delete(u.id);
        expect(await auth.findById(u.id), isNull);
        expect(await versions.current('ws:1'), '3');
      },
    );
  });

  test('CachedGeoLocator asks once per IP, known or not', () async {
    final inner = _CountingGeo();
    final geo = CachedGeoLocator(inner, store);
    expect(await geo.locate('8.8.8.8'), 'Mountain View');
    expect(await geo.locate('8.8.8.8'), 'Mountain View');
    expect(await geo.locate('9.9.9.9'), isNull);
    expect(await geo.locate('9.9.9.9'), isNull);
    expect(inner.calls, 2);
    now = now.add(const Duration(hours: 2)); // unknown expires sooner
    await geo.locate('9.9.9.9');
    await geo.locate('8.8.8.8');
    expect(inner.calls, 3);
  });

  group('failed-login lockout', () {
    test('5 failures lock the email (even with the right password); '
        'a success resets the count', () async {
      final hasher = FakePasswordHasher();
      final admins = FakeAdminRepository();
      await admins.create(
        name: 'Root',
        email: 'root@x.io',
        passwordHash: hasher.hash('admin-pass'),
      );
      final service = AuthService(
        admins,
        FakeUserRepository(),
        hasher,
        JwtTokenService(
          secret: 'test-secret-test-secret-test-secret!',
          ttl: const Duration(minutes: 5),
        ),
        refreshTokens: FakeRefreshTokenRepository(),
        sessions: FakeSessionRepository(),
        refreshCodec: SecureRefreshTokenCodec(),
        refreshTtl: const Duration(days: 30),
        limiter: RateLimiter(store),
      );
      Future<void> attempt(String password) =>
          service.login(LoginDto(email: 'root@x.io', password: password));

      for (var i = 0; i < 4; i++) {
        await expectLater(
          attempt('nope'),
          throwsA(isA<UnauthorizedException>()),
        );
      }
      await attempt('admin-pass'); // resets
      for (var i = 0; i < 5; i++) {
        await expectLater(
          attempt('nope'),
          throwsA(isA<UnauthorizedException>()),
        );
      }
      await expectLater(
        attempt('admin-pass'),
        throwsA(isA<TooManyRequestsException>()),
      );
      now = now.add(AuthService.failedLogins.window);
      await attempt('admin-pass');
    });
  });
}
