import 'package:acanthis/acanthis.dart';

import '../../entities/permission.dart';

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

/// A department of the calling admin, or `null` for none.
final userDepartmentIdSchema = number().integer().positive().nullable();

/// `Permission` keys (`projects.create`, `inbox`, …); unknown ones are 422.
/// Only an admin may set them.
final userPermissionsSchema = string()
    .refine(
      onCheck: (v) => Permission.tryParse(v) != null,
      error: 'Unknown permission',
      name: 'permission',
    )
    .list()
    .max(Permission.values.length * 2);

/// The owner (`adminId`) is the calling admin, never part of the body.
/// `departmentId` is optional (no department).
final createUserSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
  'password': userPasswordSchema,
  'departmentId': userDepartmentIdSchema,
  'permissions': userPermissionsSchema,
}).optionals(['departmentId', 'permissions']);

/// PATCH semantics: every field optional, but at least one required.
/// `isActive: false` deactivates the user (signs them out everywhere),
/// `true` reactivates them.
final updateUserSchema =
    object({
      'name': userNameSchema,
      'email': userEmailSchema,
      'password': userPasswordSchema,
      'departmentId': userDepartmentIdSchema,
      'isActive': boolean(),
      'permissions': userPermissionsSchema,
    }).partial().refine(
      onCheck: (m) => m.isNotEmpty,
      error:
          'Provide at least one of: name, email, password, departmentId, '
          'isActive, permissions',
      name: 'notEmpty',
    );
