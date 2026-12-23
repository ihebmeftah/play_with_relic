import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/task_enums.dart';
import 'task_schemas.dart';

part 'create_task_dto.freezed.dart';
part 'create_task_dto.g.dart';

/// Input DTO for `POST /api/v1/tasks` (owned by the caller). `dueDate` is a
/// validated `YYYY-MM-DD` string; the service converts it.
@freezed
abstract class CreateTaskDto with _$CreateTaskDto {
  const factory CreateTaskDto({
    required String title,
    String? description,
    @Default(TaskStatus.todo) TaskStatus status,
    @Default(TaskPriority.medium) TaskPriority priority,
    String? dueDate,
    int? projectId,
    int? assigneeId,

    /// The caller's staged uploads to attach.
    @Default(<int>[]) List<int> attachmentIds,
  }) = _CreateTaskDto;

  /// Raw mapping only — no validation. Use [CreateTaskDto.validated].
  factory CreateTaskDto.fromJson(Map<String, dynamic> json) =>
      _$CreateTaskDtoFromJson(json);

  /// Validates against [createTaskSchema]; throws `ValidationException`.
  factory CreateTaskDto.validated(Map<String, dynamic> json) =>
      validate(createTaskSchema, json, CreateTaskDto.fromJson);
}
