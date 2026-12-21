import 'package:relic/relic.dart';

import '../config/app_config.dart';
import '../controllers/docs_controller.dart';
import '../controllers/health_controller.dart';
import '../controllers/user_controller.dart';
import '../core/http/json_response.dart';
import '../middleware/api_key_auth.dart';
import 'docs_routes.dart';
import 'health_routes.dart';
import 'user_routes.dart';

/// Builds the application router: every route and route-scoped middleware.
///
/// To add a resource: create its controller + `XxxRoutes` and inject it
/// into the `/api/v1` group below.
RelicRouter buildRouter({
  required AppConfig config,
  required HealthController healthController,
  required DocsController docsController,
  required UserController userController,
}) {
  final router = RelicRouter()
    ..inject(HealthRoutes(healthController))
    ..inject(DocsRoutes(docsController));

  router
      .group('/api/v1')
      .inject(UserRoutes(userController, auth: apiKeyAuth(config.apiKey)));

  router.fallback = respondWith(
    (req) => JsonResponse.error(404, 'Route ${req.url.path} not found'),
  );
  return router;
}
