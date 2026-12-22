import 'package:relic/relic.dart';

import '../controllers/dashboard_controller.dart';

/// Mounts `GET /dashboard`.
class DashboardRoutes implements RouterInjectable {
  DashboardRoutes(this._controller, {required this.authenticated});

  final DashboardController _controller;
  final Middleware authenticated;

  @override
  void injectIn(RelicRouter router) {
    router.get('/dashboard', authenticated(_controller.show));
  }
}
