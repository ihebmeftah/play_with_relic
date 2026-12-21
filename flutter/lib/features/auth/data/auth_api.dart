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

  /// The Relic API requires an **admin** token here (no public sign-up).
  /// The interceptor attaches the current token if there is one.
  @POST('/api/v1/auth/register')
  Future<ApiResponse<User>> register(@Body() RegisterRequest body);

  /// Any valid token.
  @GET('/api/v1/auth/me')
  Future<ApiResponse<User>> me();
}
