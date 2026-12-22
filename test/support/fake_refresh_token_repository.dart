import 'package:play_with_relic/src/entities/refresh_token.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/repositories/refresh_token_repository.dart';

/// In-memory [RefreshTokenRepository] for unit tests (no DB).
class FakeRefreshTokenRepository implements RefreshTokenRepository {
  final _rows = <int, RefreshToken>{};
  final _byHash = <String, int>{};
  var _nextId = 1;

  /// Test helper: every stored token.
  Iterable<RefreshToken> get all => _rows.values;

  /// Test helper: moves a token's expiry (e.g. into the past).
  void setExpiry(int id, DateTime expiresAt) =>
      _rows[id] = _rows[id]!.copyWith(expiresAt: expiresAt);

  @override
  Future<RefreshToken> create({
    required String tokenHash,
    required Role role,
    required int accountId,
    required int sessionId,
    required DateTime expiresAt,
  }) async {
    final token = RefreshToken(
      id: _nextId++,
      role: role,
      accountId: accountId,
      sessionId: sessionId,
      expiresAt: expiresAt,
    );
    _byHash[tokenHash] = token.id;
    return _rows[token.id] = token;
  }

  @override
  Future<RefreshToken?> findByHash(String tokenHash) async =>
      _rows[_byHash[tokenHash]];

  @override
  Future<bool> revoke(int id) async {
    final token = _rows[id];
    if (token == null || token.revokedAt != null) return false;
    _rows[id] = token.copyWith(revokedAt: DateTime.now());
    return true;
  }

  @override
  Future<void> revokeAllForUser(int userId) async {
    for (final t in _rows.values.toList()) {
      if (t.role == Role.user && t.accountId == userId && t.revokedAt == null) {
        _rows[t.id] = t.copyWith(revokedAt: DateTime.now());
      }
    }
  }
}
