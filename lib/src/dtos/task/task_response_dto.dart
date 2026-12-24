import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/attachment.dart';
import '../../entities/project.dart';
import '../../entities/task.dart';
import '../../entities/task_enums.dart';
import '../../entities/user.dart';
import '../../services/task_service.dart' show TaskView;
import '../project/project_schemas.dart';

import '../attachment/attachment_response_dto.dart';

part 'task_response_dto.freezed.dart';
part 'task_response_dto.g.dart';

/// `{id, name}` of the task's project.
@freezed
abstract class TaskProjectDto with _$TaskProjectDto {
  const factory TaskProjectDto({required int id, required String name}) =
      _TaskProjectDto;

  factory TaskProjectDto.fromJson(Map<String, dynamic> json) =>
      _$TaskProjectDtoFromJson(json);
}

/// `{id, name, email}` of the assignee.
@freezed
abstract class TaskAssigneeDto with _$TaskAssigneeDto {
  const factory TaskAssigneeDto({
    required int id,
    required String name,
    required String email,
  }) = _TaskAssigneeDto;

  factory TaskAssigneeDto.fromJson(Map<String, dynamic> json) =>
      _$TaskAssigneeDtoFromJson(json);
}

/// Output DTO: a task with its project and assignee embedded, so the board
/// renders without extra calls. `dueDate` is `YYYY-MM-DD`.
@freezed
abstract class TaskResponseDto with _$TaskResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory TaskResponseDto({
    required int id,
    required String title,
    String? description,
    required TaskStatus status,
    required TaskPriority priority,
    String? dueDate,
    TaskProjectDto? project,
    TaskAssigneeDto? assignee,
    required DateTime createdAt,
    DateTime? updatedAt,
    @Default(<AttachmentResponseDto>[]) List<AttachmentResponseDto> attachments,
  }) = _TaskResponseDto;

  factory TaskResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TaskResponseDtoFromJson(json);

  factory TaskResponseDto.fromView(TaskView v) => TaskResponseDto.fromEntity(
    v.task,
    project: v.project,
    assignee: v.assignee,
    attachments: v.attachments,
  );

  factory TaskResponseDto.fromEntity(
    Task t, {
    Project? project,
    User? assignee,
    List<Attachment> attachments = const [],
  }) => TaskResponseDto(
    id: t.id,
    title: t.title,
    description: t.description,
    status: t.status,
    priority: t.priority,
    dueDate: t.dueDate == null ? null : formatDay(t.dueDate!),
    project: project == null
        ? null
        : TaskProjectDto(id: project.id, name: project.name),
    assignee: assignee == null
        ? null
        : TaskAssigneeDto(
            id: assignee.id,
            name: assignee.name,
            email: assignee.email,
          ),
    createdAt: t.createdAt.toUtc(),
    updatedAt: t.updatedAt?.toUtc(),
    attachments: [
      for (final a in attachments) AttachmentResponseDto.fromEntity(a),
    ],
  );
}
