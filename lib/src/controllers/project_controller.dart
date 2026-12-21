import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';
import '../core/http/pagination.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/project/create_project_dto.dart';
import '../dtos/project/project_response_dto.dart';
import '../dtos/project/update_project_dto.dart';
import '../entities/project_enums.dart';
import '../middleware/authenticate.dart';
import '../services/project_service.dart';

/// HTTP layer for projects. Admin-only routes: the caller
/// (`req.auth.id`) is the owning admin.
class ProjectController {
  ProjectController(this._service);

  final ProjectService _service;

  /// GET /api/v1/projects?page=&pageSize=&status=&priority=&departmentId=&search=
  /// — one page of the caller's projects, newest first, with `meta`.
  Future<Response> index(Request req) async {
    final query = req.url.queryParameters;
    final status = _enumParam(query, 'status', ProjectStatus.values);
    final priority = _enumParam(query, 'priority', ProjectPriority.values);
    final page = await _service.list(req.auth.id, req.readPageRequest(), (
      status: status,
      priority: priority,
      departmentId: req.queryParameters(departmentIdQueryParam),
      search: query['search'],
    ));
    return JsonResponse.ok({
      'data': page.items.map(_json).toList(),
      'meta': pageMeta(page),
    });
  }

  /// GET /api/v1/projects/:id
  Future<Response> show(Request req) async {
    final view = await _service.getById(
      req.auth.id,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': _json(view)});
  }

  /// POST /api/v1/projects
  Future<Response> store(Request req) async {
    final dto = CreateProjectDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(await _service.create(req.auth.id, dto)),
    });
  }

  /// PUT/PATCH /api/v1/projects/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateProjectDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(await _service.update(req.auth.id, id, dto)),
    });
  }

  /// DELETE /api/v1/projects/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.auth.id, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }

  /// `?key=` as one of [values] (by name); absent/empty = `null`, unknown
  /// value = 422.
  static T? _enumParam<T extends Enum>(
    Map<String, String> query,
    String key,
    List<T> values,
  ) {
    final raw = query[key];
    if (raw == null || raw.isEmpty) return null;
    for (final v in values) {
      if (v.name == raw) return v;
    }
    throw ValidationException({
      key: 'Must be one of: ${values.map((v) => v.name).join(', ')}',
    });
  }

  static Map<String, dynamic> _json(ProjectView v) =>
      ProjectResponseDto.fromEntity(
        v.project,
        department: v.department,
        lead: v.lead,
      ).toJson();
}
