import 'package:json_annotation/json_annotation.dart';

import 'user.dart';

part 'auth_token.g.dart';

/// `data` of `POST /auth/login`, `/auth/register` and `/auth/refresh`.
@JsonSerializable(createToJson: false)
class AuthToken {
  const AuthToken({
    required this.accessToken,
    required this.expiresIn,
    required this.user,
    this.tokenType = 'Bearer',
    this.refreshToken,
    this.refreshExpiresIn,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenFromJson(json);

  final String accessToken;
  final String tokenType;

  /// Seconds until [accessToken] expires.
  final int expiresIn;

  /// Single-use; swapped for a new pair by `POST /auth/refresh`.
  /// Nullable only to tolerate an older API.
  final String? refreshToken;

  /// Seconds until [refreshToken] expires.
  final int? refreshExpiresIn;
  final User user;
}
