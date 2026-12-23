import 'package:acanthis/acanthis.dart';

import '../attachment/attachment_schemas.dart';
import '../../entities/task_enums.dart';
import '../project/project_schemas.dart' show projectDateSchema;

/// Acanthis schemas for task payloads. Unknown keys are stripped. Dates use
/// the same `YYYY-MM-DD` rules as projects (`parseDay` / `formatDay`).
final taskTitleSchema = string()
    .max(200)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Title must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

final taskDescriptionSchema = string().max(2000).nullable();

final taskStatusSchema = string().enumerated(
  TaskStatus.values,
  message:
      'Status must be one of: '
      '${TaskStatus.values.map((s) => s.name).join(', ')}',
);

final taskPrioritySchema = string().enumerated(
  TaskPriority.values,
  message:
      'Priority must be one of: '
      '${TaskPriority.values.map((p) => p.name).join(', ')}',
);

final taskRefSchema = number().integer().positive().nullable();

final _taskFields = <String, AcanthisType<dynamic>>{
  'title': taskTitleSchema,
  'description': taskDescriptionSchema,
  'status': taskStatusSchema,
  'priority': taskPrioritySchema,
  'dueDate': projectDateSchema,
  'projectId': taskRefSchema,
  'assigneeId': taskRefSchema,
};

const _taskOptionals = [
  'description',
  'status',
  'priority',
  'dueDate',
  'projectId',
  'assigneeId',
];

/// Everything but `title` is optional; `status` defaults to `todo`,
/// `priority` to `medium`, `projectId` to none (a standalone task).
final createTaskSchema = object({
  ..._taskFields,
  'attachmentIds': attachmentIdsSchema,
}).optionals([..._taskOptionals, 'attachmentIds']);

/// PATCH semantics: every field optional, but at least one required.
/// `null` clears a nullable field; an absent key leaves it unchanged. A
/// drag-and-drop move on the board sends only `{"status": ...}`.
final updateTaskSchema =
    object({
      ..._taskFields,
      'addAttachmentIds': attachmentIdsSchema,
      'removeAttachmentIds': attachmentIdsSchema,
    }).partial().refine(
      onCheck: (m) => m.isNotEmpty,
      error:
          'Provide at least one of: title, description, status, priority, '
          'dueDate, projectId, assigneeId, addAttachmentIds, '
          'removeAttachmentIds',
      name: 'notEmpty',
    );
