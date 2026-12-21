import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_response_dto.dart';

part 'auth_token_response_dto.freezed.dart';
part 'auth_token_response_dto.g.dart';

/// Output DTO for a successful login or registration.
@freezed
abstract class AuthTokenResponseDto with _$AuthTokenResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory AuthTokenResponseDto({
    required String accessToken,
    @Default('Bearer') String tokenType,

    /// Seconds until [accessToken] expires.
    required int expiresIn,

    /// The signed-in admin or user (JSON key kept as `user`).
    required AccountResponseDto user,
  }) = _AuthTokenResponseDto;

  factory AuthTokenResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenResponseDtoFromJson(json);
}
