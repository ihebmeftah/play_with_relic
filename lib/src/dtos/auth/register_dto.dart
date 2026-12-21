import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'auth_schemas.dart';

part 'register_dto.freezed.dart';
part 'register_dto.g.dart';

/// Input DTO for `POST /api/v1/users` and `POST /api/v1/auth/register`.
/// [password] is plain text here; the service hashes it before storage.
@freezed
abstract class RegisterDto with _$RegisterDto {
  const factory RegisterDto({
    required String name,
    required String email,
    required String password,
  }) = _RegisterDto;

  /// Raw mapping only — no validation. Use [RegisterDto.validated] for input.
  factory RegisterDto.fromJson(Map<String, dynamic> json) =>
      _$RegisterDtoFromJson(json);

  /// Validates against [registerSchema]; throws `ValidationException`.
  factory RegisterDto.validated(Map<String, dynamic> json) =>
      validate(registerSchema, json, RegisterDto.fromJson);
}
