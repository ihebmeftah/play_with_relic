import 'package:freezed_annotation/freezed_annotation.dart';

import '../user/user_response_dto.dart';

part 'auth_token_response_dto.freezed.dart';
part 'auth_token_response_dto.g.dart';

/// Output DTO for a successful login.
@freezed
abstract class AuthTokenResponseDto with _$AuthTokenResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory AuthTokenResponseDto({
    required String accessToken,
    @Default('Bearer') String tokenType,

    /// Seconds until [accessToken] expires.
    required int expiresIn,
    required UserResponseDto user,
  }) = _AuthTokenResponseDto;

  factory AuthTokenResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenResponseDtoFromJson(json);
}
