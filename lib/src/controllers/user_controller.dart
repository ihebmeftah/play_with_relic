import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/pagination.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../dtos/user/user_response_dto.dart';
import '../entities/user.dart';
import '../middleware/require_permission.dart';
import '../services/user_service.dart';

/// HTTP layer for users: parse request → call service → render DTO.
/// The workspace is the caller's (`req.orgId`): its admin, or one of its
/// users holding `users.*` permissions (`req.actingUserId`).
class UserController {
  UserController(this._service);

  final UserService _service;

  /// GET /api/v1/users?page=&pageSize=&departmentId= — one page of the
  /// caller's users, with `meta` (page, pageSize, total, totalPages).
  Future<Response> index(Request req) async {
    final page = await _service.list(
      req.orgId,
      req.readPageRequest(),
      departmentId: req.queryParameters(departmentIdQueryParam),
    );
    return JsonResponse.ok({
      'data': page.items.map(_json).toList(),
      'meta': pageMeta(page),
    });
  }

  /// GET /api/v1/users/:id
  Future<Response> show(Request req) async {
    final user = await _service.getById(
      req.orgId,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': _json(user)});
  }

  /// POST /api/v1/users
  Future<Response> store(Request req) async {
    final dto = CreateUserDto.validated(await req.readJsonObject());
    final user = await _service.create(
      req.orgId,
      dto,
      actingUserId: req.actingUserId,
    );
    return JsonResponse.created({'data': _json(user)});
  }

  /// PUT/PATCH /api/v1/users/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateUserDto.validated(await req.readJsonObject());
    final user = await _service.update(
      req.orgId,
      id,
      dto,
      actingUserId: req.actingUserId,
    );
    return JsonResponse.ok({'data': _json(user)});
  }

  /// DELETE /api/v1/users/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(
      req.orgId,
      req.pathParameters.get(idParam),
      actingUserId: req.actingUserId,
    );
    return JsonResponse.noContent();
  }

  Map<String, dynamic> _json(User user) => UserResponseDto.fromEntity(
    user,
    online: _service.isOnline(user.id),
  ).toJson();
}
