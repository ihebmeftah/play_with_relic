import 'package:relic/relic.dart';

import '../controllers/health_controller.dart';

class HealthRoutes implements RouterInjectable {
  HealthRoutes(this._controller);

  final HealthController _controller;

  @override
  void injectIn(RelicRouter router) {
    router.get('/health', _controller.check);
  }
}
