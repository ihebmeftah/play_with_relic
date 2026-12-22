import 'package:orm/query.dart';

import '../database/connection.dart';
import '../entities/account_ref.dart';
import '../entities/role.dart';
import '../entities/session.dart';
import '../models/models.dart';

/// Data-access contract for sessions (one per sign-in).
abstract interface class SessionRepository {
  Future<Session> create({
    required AccountRef account,
    String? userAgent,
    String? ipAddress,
    required DateTime expiresAt,
  });

  Future<Session?> findById(int id);

  /// [account]'s sessions that are neither revoked nor expired at [now].
  Future<List<Session>> findActive(AccountRef account, DateTime now);

  /// Saves user agent, IP, location, `lastActiveAt` and `expiresAt`
  /// (never `revokedAt`: use [revoke]).
  Future<void> update(Session session);

  /// Ends the session **only if it is still active**, atomically. `false`
  /// if it was already revoked (or doesn't exist).
  Future<bool> revoke(int id);

  /// Ends every active session of [account] except [keep]. Returns the ids
  /// it ended.
  Future<List<int>> revokeAll(AccountRef account, {int? keep});
}

/// PostgreSQL implementation using `package:orm`.
class OrmSessionRepository implements SessionRepository {
  OrmSessionRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Session> create({
    required AccountRef account,
    String? userAgent,
    String? ipAddress,
    required DateTime expiresAt,
  }) async {
    final now = DateTime.now();
    final row = await _db.sessions.create(
      adminId: account.role == Role.admin ? account.id : null,
      userId: account.role == Role.user ? account.id : null,
      userAgent: userAgent,
      ipAddress: ipAddress,
      createdAt: now,
      lastActiveAt: now,
      expiresAt: expiresAt,
    );
    return row.toEntity();
  }

  @override
  Future<Session?> findById(int id) async =>
      (await _db.sessions.get(id))?.toEntity();

  @override
  Future<List<Session>> findActive(AccountRef account, DateTime now) async {
    final rows =
        await (account.role == Role.admin
                ? _db.sessions.where(
                    adminId: eq<int?>(account.id),
                    revokedAt: eq<DateTime?>(null),
                    expiresAt: gt(now),
                  )
                : _db.sessions.where(
                    userId: eq<int?>(account.id),
                    revokedAt: eq<DateTime?>(null),
                    expiresAt: gt(now),
                  ))
            .orderBy(lastActiveAt: desc)
            .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<void> update(Session session) async {
    await _db.sessions.update(
      session.id,
      userAgent: session.userAgent,
      ipAddress: session.ipAddress,
      location: session.location,
      lastActiveAt: session.lastActiveAt,
      expiresAt: session.expiresAt,
    );
  }

  @override
  Future<bool> revoke(int id) async {
    // The generated `update` can't add `AND revoked_at IS NULL`.
    final result = await _db.session.run(
      'UPDATE "sessions" SET "revoked_at" = \$1 '
      'WHERE "id" = \$2 AND "revoked_at" IS NULL',
      parameters: [DateTime.now(), id],
    );
    return result.affectedRows == 1;
  }

  @override
  Future<List<int>> revokeAll(AccountRef account, {int? keep}) async {
    final column = account.role == Role.admin ? 'admin_id' : 'user_id';
    final result = await _db.session.run(
      'UPDATE "sessions" SET "revoked_at" = \$1 '
      'WHERE "$column" = \$2 AND "revoked_at" IS NULL AND "id" <> \$3 '
      'RETURNING "id"',
      parameters: [DateTime.now(), account.id, keep ?? 0],
    );
    return [for (final row in result.rows) (row[0] as num).toInt()];
  }
}

extension on SessionRow {
  Session toEntity() => Session(
    id: id,
    role: adminId != null ? Role.admin : Role.user,
    accountId: adminId ?? userId!,
    userAgent: userAgent,
    ipAddress: ipAddress,
    location: location,
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    expiresAt: expiresAt,
    revokedAt: revokedAt,
  );
}
