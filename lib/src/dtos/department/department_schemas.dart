import 'package:acanthis/acanthis.dart';

/// Acanthis schemas for department payloads. Unknown keys are stripped.
final departmentNameSchema = string()
    .max(100)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Name must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

/// `null` (or omitted on create) means no description.
final departmentDescriptionSchema = string().max(500).nullable();

final createDepartmentSchema = object({
  'name': departmentNameSchema,
  'description': departmentDescriptionSchema,
}).optionals(['description']);

/// PATCH semantics: every field optional, but at least one required.
/// Send `"description": null` to clear it.
final updateDepartmentSchema = createDepartmentSchema.partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: name, description',
  name: 'notEmpty',
);
