import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/request_extensions.dart';
import '../dtos/auth/account_response_dto.dart';
import '../dtos/auth/auth_token_response_dto.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/auth/refresh_dto.dart';
import '../dtos/auth/register_dto.dart';
import '../middleware/authenticate.dart';
import '../services/auth_service.dart';

/// HTTP layer for authentication.
class AuthController {
  AuthController(this._auth);

  final AuthService _auth;

  /// POST /api/v1/auth/login — public; admins and users.
  Future<Response> login(Request req) async {
    final dto = LoginDto.validated(await req.readJsonObject());
    return JsonResponse.ok({'data': _tokenJson(await _auth.login(dto))});
  }

  /// POST /api/v1/auth/register — public: creates an admin and signs in.
  Future<Response> register(Request req) async {
    final dto = RegisterDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _tokenJson(await _auth.registerAdmin(dto)),
    });
  }

  /// POST /api/v1/auth/refresh — public: refresh token → new token pair.
  Future<Response> refresh(Request req) async {
    final dto = RefreshDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _tokenJson(await _auth.refresh(dto.refreshToken)),
    });
  }

  /// POST /api/v1/auth/logout — public: revokes the refresh token.
  Future<Response> logout(Request req) async {
    final dto = RefreshDto.validated(await req.readJsonObject());
    await _auth.logout(dto.refreshToken);
    return JsonResponse.noContent();
  }

  /// GET /api/v1/auth/me — any logged-in admin or user.
  Future<Response> me(Request req) async {
    final account = await _auth.me(req.auth);
    return JsonResponse.ok({
      'data': AccountResponseDto.fromAccount(account).toJson(),
    });
  }

  Map<String, dynamic> _tokenJson(SignedIn result) => AuthTokenResponseDto(
    accessToken: result.token.token,
    expiresIn: result.token.expiresIn.inSeconds,
    refreshToken: result.refresh.token,
    refreshExpiresIn: result.refresh.expiresIn.inSeconds,
    user: AccountResponseDto.fromAccount(result.account),
  ).toJson();
}
