import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/department/create_department_dto.dart';
import '../dtos/department/department_response_dto.dart';
import '../dtos/department/update_department_dto.dart';
import '../middleware/require_permission.dart';
import '../services/department_service.dart';

/// HTTP layer for departments of the caller's workspace (`req.orgId`).
/// Writes are admin-only; reads are open to users who pick departments.
class DepartmentController {
  DepartmentController(this._service);

  final DepartmentService _service;

  /// GET /api/v1/departments — all of the caller's departments, by name.
  Future<Response> index(Request req) async {
    final departments = await _service.list(req.orgId);
    return JsonResponse.ok({'data': departments.map(_json).toList()});
  }

  /// GET /api/v1/departments/:id
  Future<Response> show(Request req) async {
    final d = await _service.getById(
      req.orgId,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': _json(d)});
  }

  /// POST /api/v1/departments
  Future<Response> store(Request req) async {
    final dto = CreateDepartmentDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(await _service.create(req.orgId, dto)),
    });
  }

  /// PUT/PATCH /api/v1/departments/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateDepartmentDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(await _service.update(req.orgId, id, dto)),
    });
  }

  /// DELETE /api/v1/departments/:id — its users keep existing, without one.
  Future<Response> destroy(Request req) async {
    await _service.delete(req.orgId, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }

  static Map<String, dynamic> _json(DepartmentSummary s) =>
      DepartmentResponseDto.fromEntity(
        s.department,
        userCount: s.userCount,
      ).toJson();
}
