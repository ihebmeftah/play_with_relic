import 'package:relic/relic.dart';

import '../controllers/overview_controller.dart';
import '../controllers/report_controller.dart';

/// Mounts `GET /calendar`, `GET /search` and `GET /reports/:type`, for any
/// signed-in account (the services scope what they see).
class OverviewRoutes implements RouterInjectable {
  OverviewRoutes(this._overview, this._reports, {required this.authenticated});

  final OverviewController _overview;
  final ReportController _reports;
  final Middleware authenticated;

  @override
  void injectIn(RelicRouter router) {
    router
      ..get('/calendar', authenticated(_overview.calendar))
      ..get('/search', authenticated(_overview.search))
      ..get('/reports/:type', authenticated(_reports.show));
  }
}
