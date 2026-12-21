import 'package:json_annotation/json_annotation.dart';

import 'user.dart';

part 'auth_token.g.dart';

/// `data` of `POST /auth/login`.
@JsonSerializable(createToJson: false)
class AuthToken {
  const AuthToken({
    required this.accessToken,
    required this.expiresIn,
    required this.user,
    this.tokenType = 'Bearer',
    this.refreshToken,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenFromJson(json);

  final String accessToken;
  final String tokenType;

  /// Seconds until [accessToken] expires.
  final int expiresIn;

  /// Not issued by the API yet; stored securely if it ever is.
  final String? refreshToken;
  final User user;
}
