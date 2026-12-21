import 'package:relic/relic.dart';

import '../controllers/docs_controller.dart';

/// API documentation: `GET /openapi.json` (spec) and `GET /docs` (Swagger UI).
class DocsRoutes implements RouterInjectable {
  DocsRoutes(this._controller);

  final DocsController _controller;

  @override
  void injectIn(RelicRouter router) {
    router
      ..get('/openapi.json', _controller.spec)
      ..get('/docs', _controller.ui);
  }
}
