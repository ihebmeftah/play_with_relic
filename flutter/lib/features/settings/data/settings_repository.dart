import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/models/user.dart';
import '../models/session.dart';
import '../models/settings_requests.dart';
import 'settings_api.dart';

/// Profile, password, photo and session use cases over [SettingsApi].
/// Throws only [ApiException].
class SettingsRepository {
  SettingsRepository(this._api);

  final SettingsApi _api;

  Future<User> updateProfile(ProfileRequest request) =>
      _guard(() async => (await _api.updateProfile(request)).data);

  Future<void> changePassword(ChangePasswordRequest request) =>
      _guard(() => _api.changePassword(request));

  /// Uploads [image] as the profile photo. A file the API would refuse
  /// (type, size) fails here with a 422-like `file` error, no request.
  Future<User> uploadAvatar(PickedImage image) => _guard(() async {
    final problem = image.problem;
    if (problem != null) {
      throw ApiException(
        kind: ApiErrorKind.validation,
        message: problem,
        fieldErrors: {'file': problem},
      );
    }
    final file = MultipartFile.fromBytes(
      image.bytes,
      filename: image.name,
      contentType: DioMediaType.parse(image.mimeType!),
    );
    return (await _api.uploadAvatar(file)).data;
  });

  Future<User> removeAvatar() =>
      _guard(() async => (await _api.removeAvatar()).data);

  Future<List<Session>> sessions() =>
      _guard(() async => (await _api.sessions()).data);

  Future<void> revokeSession(int id) => _guard(() => _api.revokeSession(id));

  /// Returns how many sessions were ended.
  Future<int> revokeOtherSessions() =>
      _guard(() async => (await _api.revokeOtherSessions()).data.revoked);

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
