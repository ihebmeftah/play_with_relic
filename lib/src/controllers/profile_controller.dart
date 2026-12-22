import 'dart:typed_data';

import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';
import '../core/http/request_extensions.dart';
import '../dtos/auth/account_response_dto.dart';
import '../dtos/auth/change_password_dto.dart';
import '../dtos/auth/update_profile_dto.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../middleware/authenticate.dart';
import '../services/profile_service.dart';

/// The `file` part of the avatar upload form.
const _avatarFile = FormFile('file');

/// Upload limits: one file of at most [ProfileService.maxAvatarBytes].
const _avatarLimits = FormLimits(
  maxBodySize: ProfileService.maxAvatarBytes + 64 * 1024,
  maxFileSize: ProfileService.maxAvatarBytes,
  maxTotalFileSize: ProfileService.maxAvatarBytes,
  maxFileCount: 1,
  maxFieldCount: 4,
  maxPartCount: 5,
);

/// HTTP layer for the caller's own account settings (admins and users).
class ProfileController {
  ProfileController(this._profile);

  final ProfileService _profile;

  /// PATCH /api/v1/auth/me — `{name?, email?}`.
  Future<Response> updateMe(Request req) async {
    final dto = UpdateProfileDto.validated(await req.readJsonObject());
    return _account(await _profile.updateProfile(_me(req), dto));
  }

  /// POST /api/v1/auth/me/password — `{currentPassword, newPassword}`.
  /// Signs out the caller's other sessions.
  Future<Response> changePassword(Request req) async {
    final dto = ChangePasswordDto.validated(await req.readJsonObject());
    await _profile.changePassword(_me(req), currentSessionId(req), dto);
    return JsonResponse.noContent();
  }

  /// PUT /api/v1/auth/me/avatar — `multipart/form-data` with a `file`.
  Future<Response> uploadAvatar(Request req) async {
    final form = await req.multipartForm(limits: _avatarLimits);
    try {
      final file = form.files.get(_avatarFile);
      final bytes = await file.read().fold(
        BytesBuilder(copy: false),
        (b, chunk) => b..add(chunk),
      );
      return _account(await _profile.setAvatar(_me(req), bytes.takeBytes()));
    } finally {
      await form.dispose();
    }
  }

  /// DELETE /api/v1/auth/me/avatar
  Future<Response> removeAvatar(Request req) async =>
      _account(await _profile.removeAvatar(_me(req)));

  /// GET /api/v1/avatars/:file — public. Names are random and a new upload
  /// gets a new name, so the file can be cached forever.
  Future<Response> avatar(Request req) async {
    final file = await _profile.avatar(req.rawPathParameters[#file] ?? '');
    return Response.ok(
      body: Body.fromData(
        Uint8List.fromList(file.bytes),
        mimeType: MimeType('image', file.type.subtype),
      ),
      headers: Headers.build((h) {
        h['cache-control'] = ['public, max-age=31536000, immutable'];
        h['x-content-type-options'] = ['nosniff'];
      }),
    );
  }

  static AccountRef _me(Request req) =>
      AccountRef(role: req.auth.role, id: req.auth.id);

  static Response _account(Account account) => JsonResponse.ok({
    'data': AccountResponseDto.fromAccount(account).toJson(),
  });
}

/// The session the caller's token belongs to (always set behind
/// `authenticate` with `AuthService.ensureActive`).
int currentSessionId(Request req) =>
    req.auth.sessionId ?? (throw const SessionEndedException());
