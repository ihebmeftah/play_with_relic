import 'package:acanthis/acanthis.dart';

import '../user/user_schemas.dart';

/// Login only checks the shape; password rules are enforced at creation.
final loginSchema = object({
  'email': userEmailSchema,
  'password': string().min(1).max(72),
});

/// `POST /auth/refresh` and `POST /auth/logout`.
final refreshSchema = object({'refreshToken': string().min(1).max(200)});

/// Admin sign-up: same fields and rules as creating a user.
final registerSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
  'password': userPasswordSchema,
});

/// `PATCH /auth/me`: name and/or email of the caller.
final updateProfileSchema =
    object({'name': userNameSchema, 'email': userEmailSchema}).partial().refine(
      onCheck: (m) => m.isNotEmpty,
      error: 'Provide at least one of: name, email',
      name: 'notEmpty',
    );

/// `POST /auth/me/password`.
final changePasswordSchema = object({
  'currentPassword': string().min(1).max(72),
  'newPassword': userPasswordSchema,
});
