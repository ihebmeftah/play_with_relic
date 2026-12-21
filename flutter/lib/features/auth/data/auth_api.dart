import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/interceptors/auth_interceptor.dart';
import '../models/auth_requests.dart';
import '../models/auth_token.dart';
import '../models/user.dart';

part 'auth_api.g.dart';

/// `/api/v1/auth/*` endpoints. See `endpoint.md` in the repository root.
@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  /// Public.
  @POST('/api/v1/auth/login')
  @Extra({AuthInterceptor.authKey: false})
  Future<ApiResponse<AuthToken>> login(@Body() LoginRequest body);

  /// Public. Creates the account and returns a token, like [login].
  @POST('/api/v1/auth/register')
  @Extra({AuthInterceptor.authKey: false})
  Future<ApiResponse<AuthToken>> register(@Body() RegisterRequest body);

  /// Any valid token.
  @GET('/api/v1/auth/me')
  Future<ApiResponse<User>> me();
}
