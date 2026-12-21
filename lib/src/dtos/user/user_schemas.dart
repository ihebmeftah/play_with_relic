import 'package:acanthis/acanthis.dart';

import '../../entities/role.dart';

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

final userRoleSchema = string().enumerated(
  Role.values,
  message: 'Role must be one of: user, admin',
);

/// `role` is optional on create (defaults to `user`).
final createUserSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
  'password': userPasswordSchema,
  'role': userRoleSchema,
}).optionals(['role']);

/// PATCH semantics: every field optional, but at least one required.
final updateUserSchema = createUserSchema.partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: name, email, password, role',
  name: 'notEmpty',
);
