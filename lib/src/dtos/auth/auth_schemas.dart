import 'package:acanthis/acanthis.dart';

import '../user/user_schemas.dart';

/// Login only checks the shape; password rules are enforced at creation.
final loginSchema = object({
  'email': userEmailSchema,
  'password': string().min(1).max(72),
});

final registerSchema = object({
  'name': userNameSchema,
  'email': userEmailSchema,
  'password': userPasswordSchema,
});
