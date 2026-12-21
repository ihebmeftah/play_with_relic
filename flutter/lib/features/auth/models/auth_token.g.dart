// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_token.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthToken _$AuthTokenFromJson(Map<String, dynamic> json) => AuthToken(
  accessToken: json['accessToken'] as String,
  expiresIn: (json['expiresIn'] as num).toInt(),
  user: User.fromJson(json['user'] as Map<String, dynamic>),
  tokenType: json['tokenType'] as String? ?? 'Bearer',
  refreshToken: json['refreshToken'] as String?,
  refreshExpiresIn: (json['refreshExpiresIn'] as num?)?.toInt(),
);
