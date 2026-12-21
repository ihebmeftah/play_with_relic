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
