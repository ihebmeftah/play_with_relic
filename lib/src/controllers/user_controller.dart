import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/pagination.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../dtos/user/user_response_dto.dart';
import '../middleware/authenticate.dart';
import '../services/user_service.dart';

/// HTTP layer for users: parse request → call service → render DTO.
/// Admin-only routes: the caller (`req.auth.id`) is the owning admin.
class UserController {
  UserController(this._service);

  final UserService _service;

  /// GET /api/v1/users?page=&pageSize=&departmentId= — one page of the
  /// caller's users, with `meta` (page, pageSize, total, totalPages).
  Future<Response> index(Request req) async {
    final page = await _service.list(
      req.auth.id,
      req.readPageRequest(),
      departmentId: req.queryParameters(departmentIdQueryParam),
    );
    return JsonResponse.ok({
      'data': page.items
          .map((u) => UserResponseDto.fromEntity(u).toJson())
          .toList(),
      'meta': pageMeta(page),
    });
  }

  /// GET /api/v1/users/:id
  Future<Response> show(Request req) async {
    final user = await _service.getById(
      req.auth.id,
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
  }

  /// POST /api/v1/users
  Future<Response> store(Request req) async {
    final dto = CreateUserDto.validated(await req.readJsonObject());
    final user = await _service.create(req.auth.id, dto);
    return JsonResponse.created({
      'data': UserResponseDto.fromEntity(user).toJson(),
    });
  }

  /// PUT/PATCH /api/v1/users/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateUserDto.validated(await req.readJsonObject());
    final user = await _service.update(req.auth.id, id, dto);
    return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
  }

  /// DELETE /api/v1/users/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.auth.id, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }
}
