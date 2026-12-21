import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'auth_schemas.dart';

part 'login_dto.freezed.dart';
part 'login_dto.g.dart';

/// Input DTO for `POST /api/v1/auth/login`.
@freezed
abstract class LoginDto with _$LoginDto {
  const factory LoginDto({required String email, required String password}) =
      _LoginDto;

  factory LoginDto.fromJson(Map<String, dynamic> json) =>
      _$LoginDtoFromJson(json);

  /// Validates against [loginSchema]; throws `ValidationException`.
  factory LoginDto.validated(Map<String, dynamic> json) =>
      validate(loginSchema, json, LoginDto.fromJson);
}
