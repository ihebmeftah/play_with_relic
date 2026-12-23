import 'package:acanthis/acanthis.dart';

import '../attachment/attachment_schemas.dart';
import '../../entities/project_enums.dart';

final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Parses a `YYYY-MM-DD` calendar day to UTC midnight; `null` if invalid
/// (including impossible days such as 2026-02-30).
DateTime? parseDay(String value) {
  if (!_datePattern.hasMatch(value)) return null;
  final d = DateTime.tryParse('${value}T00:00:00Z');
  if (d == null) return null;
  final roundTrip =
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  return roundTrip == value ? d : null;
}

/// `YYYY-MM-DD` of a UTC-midnight day.
String formatDay(DateTime d) => d.toUtc().toIso8601String().substring(0, 10);

/// Acanthis schemas for project payloads. Unknown keys are stripped.
final projectNameSchema = string()
    .max(150)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Name must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

final projectDescriptionSchema = string().max(2000).nullable();

final projectStatusSchema = string().enumerated(
  ProjectStatus.values,
  message:
      'Status must be one of: ${ProjectStatus.values.map((s) => s.name).join(', ')}',
);

final projectPrioritySchema = string().enumerated(
  ProjectPriority.values,
  message:
      'Priority must be one of: '
      '${ProjectPriority.values.map((p) => p.name).join(', ')}',
);

final projectDateSchema = string()
    .refine(
      onCheck: (v) => parseDay(v) != null,
      error: 'Must be a date in the format YYYY-MM-DD',
      name: 'date',
    )
    .nullable();

final projectRefSchema = number().integer().positive().nullable();

final _projectFields = <String, AcanthisType<dynamic>>{
  'name': projectNameSchema,
  'description': projectDescriptionSchema,
  'status': projectStatusSchema,
  'priority': projectPrioritySchema,
  'startDate': projectDateSchema,
  'dueDate': projectDateSchema,
  'departmentId': projectRefSchema,
  'leadId': projectRefSchema,
};

const _projectOptionals = [
  'description',
  'status',
  'priority',
  'startDate',
  'dueDate',
  'departmentId',
  'leadId',
];

/// Everything but `name` is optional; `status` defaults to `planning`,
/// `priority` to `medium`.
final createProjectSchema = object({
  ..._projectFields,
  'attachmentIds': attachmentIdsSchema,
}).optionals([..._projectOptionals, 'attachmentIds']);

/// PATCH semantics: every field optional, but at least one required.
/// `null` clears a nullable field; an absent key leaves it unchanged.
final updateProjectSchema =
    object({
      ..._projectFields,
      'addAttachmentIds': attachmentIdsSchema,
      'removeAttachmentIds': attachmentIdsSchema,
    }).partial().refine(
      onCheck: (m) => m.isNotEmpty,
      error:
          'Provide at least one of: name, description, status, priority, '
          'startDate, dueDate, departmentId, leadId, addAttachmentIds, '
          'removeAttachmentIds',
      name: 'notEmpty',
    );
