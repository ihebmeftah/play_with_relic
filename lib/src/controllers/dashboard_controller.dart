import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';
import '../dtos/dashboard/dashboard_response_dto.dart';
import '../dtos/project/project_schemas.dart';
import '../entities/permission.dart';
import '../middleware/authenticate.dart';
import '../middleware/require_permission.dart';
import '../services/dashboard_service.dart';

/// HTTP layer for the dashboard: one read-only overview of the caller's
/// workspace, scoped by their permissions.
class DashboardController {
  DashboardController(this._service);

  final DashboardService _service;

  static const _teamPermissions = {
    Permission.usersView,
    Permission.usersCreate,
    Permission.usersUpdate,
    Permission.usersDelete,
  };

  /// GET /api/v1/dashboard?today=YYYY-MM-DD — `today` is the caller's
  /// calendar day (for overdue / due today / this week); default: UTC.
  Future<Response> show(Request req) async {
    final account = req.account;
    final view = await _service.overview(
      req.orgId,
      today: _today(req.url.queryParameters['today']),
      taskScope: req.visibleTo(Permission.tasksViewAll),
      projectScope: req.visibleTo(Permission.projectsViewAll),
      withTeam: _teamPermissions.any(account.can),
    );
    return JsonResponse.ok({
      'data': DashboardResponseDto.fromView(view).toJson(),
    });
  }

  static DateTime _today(String? raw) {
    if (raw == null || raw.isEmpty) return DateTime.now().toUtc();
    return parseDay(raw) ??
        (throw ValidationException({'today': 'Must be a date (YYYY-MM-DD)'}));
  }
}
