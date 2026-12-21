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

/// bcrypt ignores bytes after 72, so longer passwords are rejected.
final userPasswordSchema = string().min(8).max(72);

/// The owner (`adminId`) is the calling admin, never part of the body.
final createUserSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
  'password': userPasswordSchema,
});

/// PATCH semantics: every field optional, but at least one required.
final updateUserSchema = createUserSchema.partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: name, email, password',
  name: 'notEmpty',
);
