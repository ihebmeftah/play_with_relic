import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../auth/models/user.dart';
import '../models/session.dart';
import '../models/settings_requests.dart';

part 'settings_api.g.dart';

/// The signed-in account's own settings: `/api/v1/auth/me*` and
/// `/api/v1/auth/sessions*`. Both roles.
@RestApi()
abstract class SettingsApi {
  factory SettingsApi(Dio dio, {String? baseUrl}) = _SettingsApi;

  /// 409 email in use; 422 field errors (name, email).
  @PATCH('/api/v1/auth/me')
  Future<ApiResponse<User>> updateProfile(@Body() ProfileRequest body);

  /// 204. 422 `currentPassword` (wrong) / `newPassword`. Signs out every
  /// other session.
  @POST('/api/v1/auth/me/password')
  Future<void> changePassword(@Body() ChangePasswordRequest body);

  /// One `file` part: PNG/JPEG/WebP/GIF, ≤ 2 MiB (413 above, 422 `file`).
  @PUT('/api/v1/auth/me/avatar')
  @MultiPart()
  Future<ApiResponse<User>> uploadAvatar(
    @Part(name: 'file') MultipartFile file,
  );

  @DELETE('/api/v1/auth/me/avatar')
  Future<ApiResponse<User>> removeAvatar();

  /// Current session first, then most recently active.
  @GET('/api/v1/auth/sessions')
  Future<ApiResponse<List<Session>>> sessions();

  /// 204. 404 unknown/ended; 400 for the current session.
  @DELETE('/api/v1/auth/sessions/{id}')
  Future<void> revokeSession(@Path('id') int id);

  /// Every session except the current one.
  @DELETE('/api/v1/auth/sessions')
  Future<ApiResponse<RevokedSessions>> revokeOtherSessions();
}
