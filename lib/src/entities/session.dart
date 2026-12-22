import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';
import 'role.dart';

part 'session.freezed.dart';

/// Where a request comes from, as the HTTP layer sees it.
typedef ClientInfo = ({String? userAgent, String? ipAddress});

/// One sign-in of an account: a browser or a device (`sessions` table).
/// Its refresh tokens rotate inside it, and access tokens carry its [id],
/// so revoking it signs that device out at once.
@freezed
abstract class Session with _$Session {
  const Session._();

  const factory Session({
    required int id,
    required Role role,
    required int accountId,
    String? userAgent,
    String? ipAddress,

    /// "Paris, France", "Local network", or `null` when unknown.
    String? location,
    required DateTime createdAt,
    required DateTime lastActiveAt,

    /// When its latest refresh token runs out.
    required DateTime expiresAt,
    DateTime? revokedAt,
  }) = _Session;

  AccountRef get account => AccountRef(role: role, id: accountId);

  /// Not signed out and not expired at [now].
  bool isActiveAt(DateTime now) => revokedAt == null && now.isBefore(expiresAt);
}
