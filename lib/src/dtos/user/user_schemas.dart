import 'package:acanthis/acanthis.dart';

/// Acanthis (Zod/Joi-style) schemas for user payloads.
/// Unknown keys are stripped; checks run before the trim transform.
final userNameSchema = string()
    .max(100)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Name must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

final userEmailSchema = string().email().max(254).toLowerCase();

final createUserSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
});

/// PATCH semantics: every field optional, but at least one required.
final updateUserSchema = createUserSchema.partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: name, email',
  name: 'notEmpty',
);
