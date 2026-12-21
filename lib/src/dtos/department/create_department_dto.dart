import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'department_schemas.dart';

part 'create_department_dto.freezed.dart';
part 'create_department_dto.g.dart';

/// Input DTO for `POST /api/v1/departments` (owned by the caller).
@freezed
abstract class CreateDepartmentDto with _$CreateDepartmentDto {
  const factory CreateDepartmentDto({
    required String name,
    String? description,
  }) = _CreateDepartmentDto;

  /// Raw mapping only — no validation. Use [CreateDepartmentDto.validated].
  factory CreateDepartmentDto.fromJson(Map<String, dynamic> json) =>
      _$CreateDepartmentDtoFromJson(json);

  /// Validates against [createDepartmentSchema]; throws `ValidationException`.
  factory CreateDepartmentDto.validated(Map<String, dynamic> json) =>
      validate(createDepartmentSchema, json, CreateDepartmentDto.fromJson);
}
