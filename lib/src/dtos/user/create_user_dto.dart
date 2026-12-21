import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/role.dart';
import 'user_schemas.dart';

part 'create_user_dto.freezed.dart';
part 'create_user_dto.g.dart';

/// Input DTO for `POST /api/v1/users` and `POST /api/v1/auth/register`.
/// [password] is plain text here; the service hashes it before storage.
@freezed
abstract class CreateUserDto with _$CreateUserDto {
  const factory CreateUserDto({
    required String name,
    required String email,
    required String password,
    @Default(Role.user) Role role,
  }) = _CreateUserDto;

  /// Raw mapping only — no validation. Use [CreateUserDto.validated] for input.
  factory CreateUserDto.fromJson(Map<String, dynamic> json) =>
      _$CreateUserDtoFromJson(json);

  /// Validates against [createUserSchema]; throws `ValidationException`.
  factory CreateUserDto.validated(Map<String, dynamic> json) =>
      validate(createUserSchema, json, CreateUserDto.fromJson);
}
