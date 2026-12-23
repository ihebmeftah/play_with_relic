import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/project_enums.dart';
import 'project_schemas.dart';

part 'create_project_dto.freezed.dart';
part 'create_project_dto.g.dart';

/// Input DTO for `POST /api/v1/projects` (owned by the caller). Dates are
/// validated `YYYY-MM-DD` strings; the service converts them.
@freezed
abstract class CreateProjectDto with _$CreateProjectDto {
  const factory CreateProjectDto({
    required String name,
    String? description,
    @Default(ProjectStatus.planning) ProjectStatus status,
    @Default(ProjectPriority.medium) ProjectPriority priority,
    String? startDate,
    String? dueDate,
    int? departmentId,
    int? leadId,

    /// The caller's staged uploads to attach.
    @Default(<int>[]) List<int> attachmentIds,
  }) = _CreateProjectDto;

  /// Raw mapping only — no validation. Use [CreateProjectDto.validated].
  factory CreateProjectDto.fromJson(Map<String, dynamic> json) =>
      _$CreateProjectDtoFromJson(json);

  /// Validates against [createProjectSchema]; throws `ValidationException`.
  factory CreateProjectDto.validated(Map<String, dynamic> json) =>
      validate(createProjectSchema, json, CreateProjectDto.fromJson);
}
