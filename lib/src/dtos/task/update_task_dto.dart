import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/task_enums.dart';
import 'task_schemas.dart';

part 'update_task_dto.freezed.dart';
part 'update_task_dto.g.dart';

/// Input DTO for `PUT/PATCH /api/v1/tasks/:id`. All fields optional.
@freezed
abstract class UpdateTaskDto with _$UpdateTaskDto {
  const UpdateTaskDto._();

  const factory UpdateTaskDto({
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? dueDate,
    int? projectId,
    int? assigneeId,

    /// The caller's staged uploads to attach.
    @Default(<int>[]) List<int> addAttachmentIds,

    /// Attachments of this task to delete.
    @Default(<int>[]) List<int> removeAttachmentIds,

    /// Keys present in the body: for nullable fields, present + `null`
    /// means "clear", absent means "unchanged".
    // ignore: invalid_annotation_target
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(<String>{})
    Set<String> sentKeys,
  }) = _UpdateTaskDto;

  factory UpdateTaskDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateTaskDtoFromJson(json);

  /// Validates against [updateTaskSchema]; throws `ValidationException`.
  factory UpdateTaskDto.validated(Map<String, dynamic> json) => validate(
    updateTaskSchema,
    json,
    UpdateTaskDto.fromJson,
  ).copyWith(sentKeys: json.keys.toSet());

  bool sent(String key) => sentKeys.contains(key);
}
