import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'department_schemas.dart';

part 'update_department_dto.freezed.dart';
part 'update_department_dto.g.dart';

/// Input DTO for `PUT/PATCH /api/v1/departments/:id`. All fields optional.
@freezed
abstract class UpdateDepartmentDto with _$UpdateDepartmentDto {
  const factory UpdateDepartmentDto({
    String? name,
    String? description,

    /// Whether `description` was in the body: `null` then means "clear it",
    /// while an absent key means "unchanged".
    // ignore: invalid_annotation_target
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool descriptionProvided,
  }) = _UpdateDepartmentDto;

  factory UpdateDepartmentDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateDepartmentDtoFromJson(json);

  /// Validates against [updateDepartmentSchema]; throws `ValidationException`.
  factory UpdateDepartmentDto.validated(Map<String, dynamic> json) => validate(
    updateDepartmentSchema,
    json,
    UpdateDepartmentDto.fromJson,
  ).copyWith(descriptionProvided: json.containsKey('description'));
}
