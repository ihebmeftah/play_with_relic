import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/department/create_department_dto.dart';
import '../dtos/department/department_response_dto.dart';
import '../dtos/department/update_department_dto.dart';
import '../middleware/authenticate.dart';
import '../services/department_service.dart';

/// HTTP layer for departments. Admin-only routes: the caller
/// (`req.auth.id`) is the owning admin.
class DepartmentController {
  DepartmentController(this._service);

  final DepartmentService _service;

  /// GET /api/v1/departments — all of the caller's departments, by name.
  Future<Response> index(Request req) async {
    final departments = await _service.list(req.auth.id);
    return JsonResponse.ok({'data': departments.map(_json).toList()});
  }

  /// GET /api/v1/departments/:id
  Future<Response> show(Request req) async {
    final d = await _service.getById(
      req.auth.id,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': _json(d)});
  }

  /// POST /api/v1/departments
  Future<Response> store(Request req) async {
    final dto = CreateDepartmentDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(await _service.create(req.auth.id, dto)),
    });
  }

  /// PUT/PATCH /api/v1/departments/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateDepartmentDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(await _service.update(req.auth.id, id, dto)),
    });
  }

  /// DELETE /api/v1/departments/:id — its users keep existing, without one.
  Future<Response> destroy(Request req) async {
    await _service.delete(req.auth.id, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }

  static Map<String, dynamic> _json(DepartmentSummary s) =>
      DepartmentResponseDto.fromEntity(
        s.department,
        userCount: s.userCount,
      ).toJson();
}
