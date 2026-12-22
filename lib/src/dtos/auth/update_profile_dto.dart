import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'auth_schemas.dart';

part 'update_profile_dto.freezed.dart';
part 'update_profile_dto.g.dart';

/// Input DTO for `PATCH /api/v1/auth/me`. Absent = unchanged.
@freezed
abstract class UpdateProfileDto with _$UpdateProfileDto {
  const factory UpdateProfileDto({String? name, String? email}) =
      _UpdateProfileDto;

  /// Raw mapping only — no validation. Use [UpdateProfileDto.validated].
  factory UpdateProfileDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileDtoFromJson(json);

  /// Validates against [updateProfileSchema]; throws `ValidationException`.
  factory UpdateProfileDto.validated(Map<String, dynamic> json) =>
      validate(updateProfileSchema, json, UpdateProfileDto.fromJson);
}
