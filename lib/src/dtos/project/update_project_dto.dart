import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/project_enums.dart';
import 'project_schemas.dart';

part 'update_project_dto.freezed.dart';
part 'update_project_dto.g.dart';

/// Input DTO for `PUT/PATCH /api/v1/projects/:id`. All fields optional.
@freezed
abstract class UpdateProjectDto with _$UpdateProjectDto {
  const UpdateProjectDto._();

  const factory UpdateProjectDto({
    String? name,
    String? description,
    ProjectStatus? status,
    ProjectPriority? priority,
    String? startDate,
    String? dueDate,
    int? departmentId,
    int? leadId,

    /// The caller's staged uploads to attach.
    @Default(<int>[]) List<int> addAttachmentIds,

    /// Attachments of this project to delete.
    @Default(<int>[]) List<int> removeAttachmentIds,

    /// Keys present in the body: for nullable fields, present + `null`
    /// means "clear", absent means "unchanged".
    // ignore: invalid_annotation_target
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(<String>{})
    Set<String> sentKeys,
  }) = _UpdateProjectDto;

  factory UpdateProjectDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateProjectDtoFromJson(json);

  /// Validates against [updateProjectSchema]; throws `ValidationException`.
  factory UpdateProjectDto.validated(Map<String, dynamic> json) => validate(
    updateProjectSchema,
    json,
    UpdateProjectDto.fromJson,
  ).copyWith(sentKeys: json.keys.toSet());

  bool sent(String key) => sentKeys.contains(key);
}
