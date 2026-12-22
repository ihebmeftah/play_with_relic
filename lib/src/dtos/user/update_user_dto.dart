import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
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
    int? departmentId,

    /// `false` deactivates, `true` reactivates; `null` = unchanged.
    bool? isActive,

    /// `Permission` keys replacing the current ones; `null` = unchanged.
    List<String>? permissions,

    /// Whether `departmentId` was in the body: `null` then means "remove
    /// from the department", while an absent key means "unchanged".
    // ignore: invalid_annotation_target
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool departmentIdProvided,
  }) = _UpdateUserDto;

  factory UpdateUserDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserDtoFromJson(json);

  /// Validates against [updateUserSchema]; throws `ValidationException`.
  factory UpdateUserDto.validated(Map<String, dynamic> json) => validate(
    updateUserSchema,
    json,
    UpdateUserDto.fromJson,
  ).copyWith(departmentIdProvided: json.containsKey('departmentId'));
}
