import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'auth_schemas.dart';

part 'change_password_dto.freezed.dart';
part 'change_password_dto.g.dart';

/// Input DTO for `POST /api/v1/auth/me/password`. Plain text here; the
/// service checks [currentPassword] and hashes [newPassword].
@freezed
abstract class ChangePasswordDto with _$ChangePasswordDto {
  const factory ChangePasswordDto({
    required String currentPassword,
    required String newPassword,
  }) = _ChangePasswordDto;

  /// Raw mapping only — no validation. Use [ChangePasswordDto.validated].
  factory ChangePasswordDto.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordDtoFromJson(json);

  /// Validates against [changePasswordSchema]; throws `ValidationException`.
  factory ChangePasswordDto.validated(Map<String, dynamic> json) =>
      validate(changePasswordSchema, json, ChangePasswordDto.fromJson);
}
