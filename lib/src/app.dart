import 'package:relic/relic.dart';

import 'config/app_config.dart';
import 'controllers/auth_controller.dart';
import 'controllers/docs_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/user_controller.dart';
import 'core/security/password_hasher.dart';
import 'core/security/token_service.dart';
import 'database/connection.dart';
import 'middleware/cors.dart';
import 'middleware/error_handler.dart';
import 'middleware/request_id.dart';
import 'middleware/request_logger.dart';
import 'repositories/user_repository.dart';
import 'routes/api_routes.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'entities/role.dart';

/// Composition root: wires database → repositories → services → controllers
/// → routes, and wraps everything in global middleware.
///
/// Global middleware lives on an outer app that forwards `/**` to the router,
/// so it also runs for 404/405 responses (Relic skips `use` middleware for
/// unmatched routes).
RelicApp buildApp(AppConfig config, {required AppDatabase database}) {
  final users = OrmUserRepository(database);
  final hasher = BcryptPasswordHasher(cost: config.auth.bcryptCost);
  final tokens = JwtTokenService(
    secret: config.auth.jwtSecret,
    ttl: config.auth.tokenTtl,
  );
  final userService = UserService(users, hasher);
  final authService = AuthService(users, hasher, tokens);

  final router = buildRouter(
    tokens: tokens,
    healthController: HealthController(pingDatabase: database.ping),
    docsController: DocsController(),
    authController: AuthController(authService, userService),
    userController: UserController(userService),
  );

  // Order: first `use` registered on the same path is outermost.
  final app = RelicApp();
  if (config.logRequests) app.use('/', requestLogger());
  app
    ..use('/', requestId())
    ..use('/', cors(origin: config.corsOrigin))
    ..use('/', errorHandler())
    ..any('/**', router.asHandler);
  return app;
}

/// Creates the first admin from `ADMIN_EMAIL` / `ADMIN_PASSWORD` when no
/// admin exists yet. Returns a short status line for the startup log.
Future<String> bootstrapAdmin(AppConfig config, AppDatabase database) async {
  final auth = config.auth;
  final (email, password) = (auth.adminEmail, auth.adminPassword);
  if (email == null || password == null) {
    final admins = await OrmUserRepository(database).countByRole(Role.admin);
    return admins > 0
        ? 'admin account present'
        : '⚠️  no admin yet: set ADMIN_EMAIL and ADMIN_PASSWORD in .env';
  }
  final service = AuthService(
    OrmUserRepository(database),
    BcryptPasswordHasher(cost: auth.bcryptCost),
    JwtTokenService(secret: auth.jwtSecret, ttl: auth.tokenTtl),
  );
  final admin = await service.ensureAdmin(
    email: email,
    password: password,
    name: auth.adminName,
  );
  return admin == null
      ? 'admin account present'
      : 'created admin ${admin.email}';
}
