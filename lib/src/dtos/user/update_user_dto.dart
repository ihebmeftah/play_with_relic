import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/role.dart';
import 'user_schemas.dart';

part 'update_user_dto.freezed.dart';
part 'update_user_dto.g.dart';

/// Input DTO for `PUT/PATCH /api/v1/users/:id`. All fields optional.
@freezed
abstract class UpdateUserDto with _$UpdateUserDto {
  const factory UpdateUserDto({
    String? name,
    String? email,
    String? password,
    Role? role,
  }) = _UpdateUserDto;

  factory UpdateUserDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserDtoFromJson(json);

  /// Validates against [updateUserSchema]; throws `ValidationException`.
  factory UpdateUserDto.validated(Map<String, dynamic> json) =>
      validate(updateUserSchema, json, UpdateUserDto.fromJson);
}
