import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';
import 'role.dart';

part 'refresh_token.freezed.dart';

/// A stored refresh token (the hash, never the token itself) and the
/// account it belongs to: a row of `admins` or `users`, per [role].
@freezed
abstract class RefreshToken with _$RefreshToken {
  const RefreshToken._();

  const factory RefreshToken({
    required int id,
    required Role role,
    required int accountId,

    /// The sign-in this token belongs to.
    required int sessionId,
    required DateTime expiresAt,
    DateTime? revokedAt,
  }) = _RefreshToken;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  AccountRef get account => AccountRef(role: role, id: accountId);
}
