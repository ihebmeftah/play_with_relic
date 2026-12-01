import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../dtos/user/user_response_dto.dart';
import '../services/user_service.dart';

/// HTTP layer for users: parse request → call service → render DTO.
class UserController {
  UserController(this._service);

  final UserService _service;

  /// GET /api/v1/users
  Future<Response> index(Request req) async {
    final users = await _service.list();
    return JsonResponse.ok({
      'data': users.map((u) => UserResponseDto.fromEntity(u).toJson()).toList(),
    });
  }

  /// GET /api/v1/users/:id
  Future<Response> show(Request req) async {
    final user = await _service.getById(req.pathParameters.get(idParam));
    return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
  }

  /// POST /api/v1/users
  Future<Response> store(Request req) async {
    final dto = CreateUserDto.validated(await req.readJsonObject());
    final user = await _service.create(dto);
    return JsonResponse.created({
      'data': UserResponseDto.fromEntity(user).toJson(),
    });
  }

  /// PUT/PATCH /api/v1/users/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateUserDto.validated(await req.readJsonObject());
    final user = await _service.update(id, dto);
    return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
  }

  /// DELETE /api/v1/users/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }
}
