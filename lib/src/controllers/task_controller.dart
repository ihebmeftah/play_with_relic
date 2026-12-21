import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/task/create_task_dto.dart';
import '../dtos/task/task_response_dto.dart';
import '../dtos/task/update_task_dto.dart';
import '../entities/task_enums.dart';
import '../middleware/authenticate.dart';
import '../services/task_service.dart';

/// HTTP layer for tasks. Admin-only routes: the caller (`req.auth.id`) is
/// the owning admin.
class TaskController {
  TaskController(this._service);

  final TaskService _service;

  /// GET /api/v1/tasks?projectId=&withoutProject=&status=&assigneeId=&search=
  /// — every matching task of the caller, in board order (not paginated:
  /// a board shows all its cards).
  Future<Response> index(Request req) async {
    final query = req.url.queryParameters;
    final tasks = await _service.list(req.auth.id, (
      projectId: req.queryParameters(projectIdQueryParam),
      withoutProject: _boolParam(query, 'withoutProject'),
      status: _statusParam(query),
      assigneeId: req.queryParameters(assigneeIdQueryParam),
      search: query['search'],
    ));
    return JsonResponse.ok({'data': tasks.map(_json).toList()});
  }

  /// GET /api/v1/tasks/:id
  Future<Response> show(Request req) async {
    final view = await _service.getById(
      req.auth.id,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': _json(view)});
  }

  /// POST /api/v1/tasks
  Future<Response> store(Request req) async {
    final dto = CreateTaskDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(await _service.create(req.auth.id, dto)),
    });
  }

  /// PUT/PATCH /api/v1/tasks/:id (a board move sends `{status}` only)
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateTaskDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(await _service.update(req.auth.id, id, dto)),
    });
  }

  /// DELETE /api/v1/tasks/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.auth.id, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }

  /// `?status=` as a [TaskStatus]; absent/empty = `null`, unknown = 422.
  static TaskStatus? _statusParam(Map<String, String> query) {
    final raw = query['status'];
    if (raw == null || raw.isEmpty) return null;
    for (final s in TaskStatus.values) {
      if (s.name == raw) return s;
    }
    throw ValidationException({
      'status':
          'Must be one of: ${TaskStatus.values.map((s) => s.name).join(', ')}',
    });
  }

  /// `?key=true|false`; absent/empty = `false`, anything else = 422.
  static bool _boolParam(Map<String, String> query, String key) =>
      switch (query[key]) {
        null || '' || 'false' => false,
        'true' => true,
        _ => throw ValidationException({key: 'Must be true or false'}),
      };

  static Map<String, dynamic> _json(TaskView v) => TaskResponseDto.fromEntity(
    v.task,
    project: v.project,
    assignee: v.assignee,
  ).toJson();
}
