// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_token_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthTokenResponseDto _$AuthTokenResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AuthTokenResponseDto(
  accessToken: json['accessToken'] as String,
  tokenType: json['tokenType'] as String? ?? 'Bearer',
  expiresIn: (json['expiresIn'] as num).toInt(),
  user: AccountResponseDto.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuthTokenResponseDtoToJson(
  _AuthTokenResponseDto instance,
) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'tokenType': instance.tokenType,
  'expiresIn': instance.expiresIn,
  'user': instance.user.toJson(),
};
