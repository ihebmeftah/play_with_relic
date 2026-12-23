import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/attachment_response.dart';
import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/task/create_task_dto.dart';
import '../dtos/task/task_response_dto.dart';
import '../dtos/task/update_task_dto.dart';
import '../entities/task_enums.dart';
import '../entities/permission.dart';
import '../middleware/authenticate.dart';
import '../middleware/require_permission.dart';
import '../services/task_service.dart';

/// HTTP layer for tasks. The workspace is the caller's (`req.orgId`);
/// without `tasks.viewAll` a user only reaches the tasks assigned to them.
class TaskController {
  TaskController(this._service);

  final TaskService _service;

  /// GET /api/v1/tasks?projectId=&withoutProject=&status=&assigneeId=&search=
  /// — every matching task of the caller, in board order (not paginated:
  /// a board shows all its cards).
  Future<Response> index(Request req) async {
    final query = req.url.queryParameters;
    final tasks = await _service.list(req.orgId, (
      projectId: req.queryParameters(projectIdQueryParam),
      withoutProject: _boolParam(query, 'withoutProject'),
      status: _statusParam(query),
      assigneeId: req.queryParameters(assigneeIdQueryParam),
      search: query['search'],
    ), visibleTo: _visibleTo(req));
    return JsonResponse.ok({'data': tasks.map(_json).toList()});
  }

  /// GET /api/v1/tasks/:id
  Future<Response> show(Request req) async {
    final view = await _service.getById(
      req.orgId,
      req.pathParameters.get(idParam),
      visibleTo: _visibleTo(req),
    );
    return JsonResponse.ok({'data': _json(view)});
  }

  /// POST /api/v1/tasks
  Future<Response> store(Request req) async {
    final dto = CreateTaskDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(
        await _service.create(
          req.orgId,
          dto,
          by: req.account.ref,
          visibleTo: _visibleTo(req),
        ),
      ),
    });
  }

  /// PUT/PATCH /api/v1/tasks/:id (a board move sends `{status}` only)
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateTaskDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(
        await _service.update(
          req.orgId,
          id,
          dto,
          by: req.account.ref,
          visibleTo: _visibleTo(req),
        ),
      ),
    });
  }

  /// DELETE /api/v1/tasks/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(
      req.orgId,
      req.pathParameters.get(idParam),
      visibleTo: _visibleTo(req),
    );
    return JsonResponse.noContent();
  }

  /// GET /api/v1/tasks/:id/attachments/:attachmentId — the file.
  Future<Response> attachment(Request req) async => attachmentResponse(
    await _service.attachment(
      req.orgId,
      req.pathParameters.get(idParam),
      req.pathParameters.get(attachmentIdParam),
      visibleTo: _visibleTo(req),
    ),
  );

  static int? _visibleTo(Request req) => req.visibleTo(Permission.tasksViewAll);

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
    attachments: v.attachments,
  ).toJson();
}
