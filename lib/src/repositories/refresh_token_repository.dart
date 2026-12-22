import 'package:orm/query.dart';

import '../database/connection.dart';
import '../entities/refresh_token.dart';
import '../entities/role.dart';
import '../models/models.dart';

/// Data-access contract for refresh tokens.
abstract interface class RefreshTokenRepository {
  Future<RefreshToken> create({
    required String tokenHash,
    required Role role,
    required int accountId,
    required int sessionId,
    required DateTime expiresAt,
  });

  Future<RefreshToken?> findByHash(String tokenHash);

  /// Marks the token revoked **only if it is still active**, atomically.
  /// Returns `false` if it was already revoked (or doesn't exist), so two
  /// concurrent refreshes with the same token can't both succeed.
  Future<bool> revoke(int id);

  /// Revokes every active refresh token and session of user [userId]
  /// (deactivation).
  Future<void> revokeAllForUser(int userId);
}

/// PostgreSQL implementation using `package:orm`.
class OrmRefreshTokenRepository implements RefreshTokenRepository {
  OrmRefreshTokenRepository(this._db);

  final AppDatabase _db;

  @override
  Future<RefreshToken> create({
    required String tokenHash,
    required Role role,
    required int accountId,
    required int sessionId,
    required DateTime expiresAt,
  }) async {
    final row = await _db.refreshTokens.create(
      tokenHash: tokenHash,
      adminId: role == Role.admin ? accountId : null,
      userId: role == Role.user ? accountId : null,
      sessionId: sessionId,
      expiresAt: expiresAt,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<RefreshToken?> findByHash(String tokenHash) async {
    final rows = await _db.refreshTokens
        .where(tokenHash: eq(tokenHash))
        .limit(1)
        .all();
    return rows.isEmpty ? null : rows.single.toEntity();
  }

  @override
  Future<bool> revoke(int id) async {
    // The generated `update` can't add `AND revoked_at IS NULL`.
    final result = await _db.session.run(
      'UPDATE "refresh_tokens" SET "revoked_at" = \$1 '
      'WHERE "id" = \$2 AND "revoked_at" IS NULL',
      parameters: [DateTime.now(), id],
    );
    return result.affectedRows == 1;
  }

  @override
  Future<void> revokeAllForUser(int userId) async {
    await _db.session.run(
      'UPDATE "sessions" SET "revoked_at" = \$1 '
      'WHERE "user_id" = \$2 AND "revoked_at" IS NULL',
      parameters: [DateTime.now(), userId],
    );
    await _db.session.run(
      'UPDATE "refresh_tokens" SET "revoked_at" = \$1 '
      'WHERE "user_id" = \$2 AND "revoked_at" IS NULL',
      parameters: [DateTime.now(), userId],
    );
  }
}

extension on RefreshTokenRow {
  RefreshToken toEntity() => RefreshToken(
    id: id,
    role: adminId != null ? Role.admin : Role.user,
    accountId: adminId ?? userId!,
    sessionId: sessionId,
    expiresAt: expiresAt,
    revokedAt: revokedAt,
  );
}
