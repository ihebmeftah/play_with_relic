import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/session.dart';
import 'package:play_with_relic/src/repositories/session_repository.dart';

/// In-memory [SessionRepository] for unit tests (no DB).
class FakeSessionRepository implements SessionRepository {
  final _rows = <int, Session>{};
  var _nextId = 1;

  /// Test helper: every stored session.
  Iterable<Session> get all => _rows.values;

  /// Test helper: one session by id.
  Session operator [](int id) => _rows[id]!;

  /// Test helper: overwrites a stored session (e.g. to age it).
  void put(Session session) => _rows[session.id] = session;

  @override
  Future<Session> create({
    required AccountRef account,
    String? userAgent,
    String? ipAddress,
    required DateTime expiresAt,
  }) async {
    final now = DateTime.now();
    final session = Session(
      id: _nextId++,
      role: account.role,
      accountId: account.id,
      userAgent: userAgent,
      ipAddress: ipAddress,
      createdAt: now,
      lastActiveAt: now,
      expiresAt: expiresAt,
    );
    return _rows[session.id] = session;
  }

  @override
  Future<Session?> findById(int id) async => _rows[id];

  @override
  Future<List<Session>> findActive(AccountRef account, DateTime now) async =>
      _rows.values
          .where((s) => s.account == account && s.isActiveAt(now))
          .toList()
        ..sort((a, b) => b.lastActiveAt.compareTo(a.lastActiveAt));

  @override
  Future<void> update(Session session) async {
    final stored = _rows[session.id];
    if (stored == null) return;
    _rows[session.id] = session.copyWith(revokedAt: stored.revokedAt);
  }

  @override
  Future<bool> revoke(int id) async {
    final s = _rows[id];
    if (s == null || s.revokedAt != null) return false;
    _rows[id] = s.copyWith(revokedAt: DateTime.now());
    return true;
  }

  @override
  Future<List<int>> revokeAll(AccountRef account, {int? keep}) async {
    final ids = <int>[];
    for (final s in _rows.values.toList()) {
      if (s.account == account && s.revokedAt == null && s.id != keep) {
        await revoke(s.id);
        ids.add(s.id);
      }
    }
    return ids;
  }
}
