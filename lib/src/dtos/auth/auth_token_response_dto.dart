import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_response_dto.dart';

part 'auth_token_response_dto.freezed.dart';
part 'auth_token_response_dto.g.dart';

/// Output DTO for a successful login, registration or refresh.
@freezed
abstract class AuthTokenResponseDto with _$AuthTokenResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory AuthTokenResponseDto({
    required String accessToken,
    @Default('Bearer') String tokenType,

    /// Seconds until [accessToken] expires.
    required int expiresIn,

    /// Single-use: `POST /auth/refresh` swaps it for a new pair.
    required String refreshToken,

    /// Seconds until [refreshToken] expires.
    required int refreshExpiresIn,

    /// The signed-in admin or user (JSON key kept as `user`).
    required AccountResponseDto user,
  }) = _AuthTokenResponseDto;

  factory AuthTokenResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenResponseDtoFromJson(json);
}
