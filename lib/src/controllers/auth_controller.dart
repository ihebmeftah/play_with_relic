import 'package:play_with_relic/src/dtos/auth/register_dto.dart';
import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/request_extensions.dart';
import '../dtos/auth/auth_token_response_dto.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/user/user_response_dto.dart';
import '../middleware/authenticate.dart';
import '../services/auth_service.dart';

/// HTTP layer for authentication.
class AuthController {
  AuthController(this._auth);

  final AuthService _auth;

  /// POST /api/v1/auth/login — public.
  Future<Response> login(Request req) async {
    final dto = LoginDto.validated(await req.readJsonObject());
    final result = await _auth.login(dto);
    return JsonResponse.ok({
      'data': AuthTokenResponseDto(
        accessToken: result.token.token,
        expiresIn: result.token.expiresIn.inSeconds,
        user: UserResponseDto.fromEntity(result.user),
      ).toJson(),
    });
  }

  /// POST /api/v1/auth/register — admin only: creates an account.
  Future<Response> register(Request req) async {
    final dto = RegisterDto.validated(await req.readJsonObject());
    final registerUser = await _auth.registerAdmin(dto);
    return JsonResponse.ok({
      'data': AuthTokenResponseDto(
        accessToken: registerUser.token.token,
        expiresIn: registerUser.token.expiresIn.inSeconds,
        user: UserResponseDto.fromEntity(registerUser.user),
      ).toJson(),
    });
  }

  /// GET /api/v1/auth/me — any logged-in user.
  Future<Response> me(Request req) async {
    final user = await _auth.me(req.auth);
    return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
  }
}
