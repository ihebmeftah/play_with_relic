import 'package:relic/relic.dart';

import 'config/app_config.dart';
import 'controllers/docs_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/user_controller.dart';
import 'database/connection.dart';
import 'middleware/cors.dart';
import 'middleware/error_handler.dart';
import 'middleware/request_id.dart';
import 'middleware/request_logger.dart';
import 'repositories/user_repository.dart';
import 'routes/api_routes.dart';
import 'services/user_service.dart';

/// Composition root: wires database → repositories → services → controllers
/// → routes, and wraps everything in global middleware.
///
/// Global middleware lives on an outer app that forwards `/**` to the router,
/// so it also runs for 404/405 responses (Relic skips `use` middleware for
/// unmatched routes).
RelicApp buildApp(AppConfig config, {required AppDatabase database}) {
  final userService = UserService(OrmUserRepository(database));

  final router = buildRouter(
    config: config,
    healthController: HealthController(pingDatabase: database.ping),
    docsController: DocsController(),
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
