import 'dart:convert';

import '../../core/cache/key_value_store.dart';
import '../../entities/account_ref.dart';
import '../../entities/role.dart';
import '../../entities/session.dart';
import '../session_repository.dart';

/// [SessionRepository] that caches [findById] (read on every authenticated
/// request) for [ttl]. Every write goes through here and drops the cached
/// copy first, so a revoked session is never served from the cache.
class CachedSessionRepository implements SessionRepository {
  CachedSessionRepository(
    this._inner,
    this._store, {
    this.ttl = const Duration(seconds: 30),
  });

  final SessionRepository _inner;
  final KeyValueStore _store;
  final Duration ttl;

  static String key(int id) => 'auth:session:$id';

  @override
  Future<Session?> findById(int id) async {
    final cached = await _store.get(key(id));
    final hit = cached == null ? null : _decode(cached);
    if (hit != null) return hit;
    final session = await _inner.findById(id);
    if (session != null) {
      await _store.set(key(id), _encode(session), ttl: ttl);
    }
    return session;
  }

  @override
  Future<Session> create({
    required AccountRef account,
    String? userAgent,
    String? ipAddress,
    required DateTime expiresAt,
  }) => _inner.create(
    account: account,
    userAgent: userAgent,
    ipAddress: ipAddress,
    expiresAt: expiresAt,
  );

  @override
  Future<List<Session>> findActive(AccountRef account, DateTime now) =>
      _inner.findActive(account, now);

  @override
  Future<void> update(Session session) async {
    await _inner.update(session);
    await _store.delete([key(session.id)]);
  }

  @override
  Future<bool> revoke(int id) async {
    // Before and after: a concurrent read can't re-cache the live copy.
    await _store.delete([key(id)]);
    final revoked = await _inner.revoke(id);
    await _store.delete([key(id)]);
    return revoked;
  }

  @override
  Future<List<int>> revokeAll(AccountRef account, {int? keep}) async {
    final ids = await _inner.revokeAll(account, keep: keep);
    await _store.delete([for (final id in ids) key(id)]);
    return ids;
  }

  static String _encode(Session s) => jsonEncode({
    'id': s.id,
    'role': s.role.name,
    'accountId': s.accountId,
    'userAgent': s.userAgent,
    'ipAddress': s.ipAddress,
    'location': s.location,
    'createdAt': s.createdAt.toUtc().toIso8601String(),
    'lastActiveAt': s.lastActiveAt.toUtc().toIso8601String(),
    'expiresAt': s.expiresAt.toUtc().toIso8601String(),
    'revokedAt': s.revokedAt?.toUtc().toIso8601String(),
  });

  static Session? _decode(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      DateTime? day(Object? v) => v == null ? null : DateTime.parse('$v');
      return Session(
        id: m['id']! as int,
        role: Role.values.byName(m['role']! as String),
        accountId: m['accountId']! as int,
        userAgent: m['userAgent'] as String?,
        ipAddress: m['ipAddress'] as String?,
        location: m['location'] as String?,
        createdAt: day(m['createdAt'])!,
        lastActiveAt: day(m['lastActiveAt'])!,
        expiresAt: day(m['expiresAt'])!,
        revokedAt: day(m['revokedAt']),
      );
    } catch (_) {
      return null; // unreadable (older format): treated as a miss
    }
  }
}
