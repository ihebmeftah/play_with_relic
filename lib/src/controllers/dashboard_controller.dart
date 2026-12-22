import 'dart:convert';

import 'package:relic/relic.dart';

import '../core/cache/cache_versions.dart';
import '../core/cache/key_value_store.dart';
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
///
/// With a [KeyValueStore] the response is cached for [cacheTtl] per
/// workspace + scope + day (`dash:…`). The key carries the workspace's
/// [CacheVersions] number, which task/project/user writes bump, so a change
/// shows up at once; only the `team.online` count may lag by [cacheTtl].
class DashboardController {
  DashboardController(
    this._service, {
    KeyValueStore? cache,
    this.cacheTtl = const Duration(seconds: 30),
  }) : _cache = cache,
       _versions = cache == null ? null : CacheVersions(cache);

  final DashboardService _service;
  final KeyValueStore? _cache;
  final CacheVersions? _versions;
  final Duration cacheTtl;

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
    final orgId = req.orgId;
    final today = _today(req.url.queryParameters['today']);
    final taskScope = req.visibleTo(Permission.tasksViewAll);
    final projectScope = req.visibleTo(Permission.projectsViewAll);
    final withTeam = _teamPermissions.any(account.can);

    final cache = _cache;
    String? key;
    if (cache != null) {
      final version = await _versions!.current(CacheVersions.workspace(orgId));
      key = [
        'dash:$orgId:v$version',
        'tasks=${taskScope ?? 'all'}',
        'projects=${projectScope ?? 'all'}',
        'team=$withTeam',
        formatDay(today),
      ].join(':');
      final cached = await cache.get(key);
      if (cached != null) return JsonResponse.ok({'data': jsonDecode(cached)});
    }

    final view = await _service.overview(
      orgId,
      today: today,
      taskScope: taskScope,
      projectScope: projectScope,
      withTeam: withTeam,
    );
    final data = DashboardResponseDto.fromView(view).toJson();
    if (cache != null) await cache.set(key!, jsonEncode(data), ttl: cacheTtl);
    return JsonResponse.ok({'data': data});
  }

  static DateTime _today(String? raw) {
    if (raw == null || raw.isEmpty) return DateTime.now().toUtc();
    return parseDay(raw) ??
        (throw ValidationException({'today': 'Must be a date (YYYY-MM-DD)'}));
  }
}
