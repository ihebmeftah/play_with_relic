import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/user.dart';
import '../../inbox/controllers/inbox_controllers.dart';
import '../../inbox/models/inbox.dart';
import '../data/image_file_picker.dart';
import '../data/settings_repository.dart';
import '../models/session.dart';
import '../models/settings_requests.dart';

part 'settings_controllers.g.dart';

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) => getIt<SettingsRepository>();

@Riverpod(keepAlive: true)
ImageFilePicker imageFilePicker(Ref ref) => getIt<ImageFilePicker>();

/// Profile form (name, email). On success the signed-in user is replaced.
@riverpod
class ProfileFormController extends _$ProfileFormController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(ProfileRequest request) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(settingsRepositoryProvider).updateProfile(request),
    );
    if (!ref.mounted) return false;
    switch (result) {
      case AsyncData(:final value):
        ref.read(sessionControllerProvider.notifier).updated(value);
        state = const AsyncData(null);
        return true;
      case AsyncError(:final error, :final stackTrace):
        state = AsyncError(error, stackTrace);
      default:
    }
    return false;
  }
}

/// Change-password form. The server signs out every other session, so
/// the sessions list is refreshed.
@riverpod
class PasswordFormController extends _$PasswordFormController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(ChangePasswordRequest request) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(settingsRepositoryProvider).changePassword(request),
    );
    if (!ref.mounted) return false;
    state = result;
    if (result.hasError) return false;
    ref.invalidate(sessionsProvider);
    return true;
  }
}

/// What the photo controller is doing (for the buttons' spinners).
enum AvatarAction { idle, uploading, removing }

/// Profile photo: pick + upload, or remove. State = the running action
/// (`AsyncData(uploading)` while busy). Errors, including a file the API
/// would refuse (checked before uploading), become `AsyncError` for the
/// view to toast.
@riverpod
class AvatarController extends _$AvatarController {
  @override
  FutureOr<AvatarAction> build() => AvatarAction.idle;

  bool get _busy =>
      state.value == AvatarAction.uploading ||
      state.value == AvatarAction.removing;

  /// Opens the file dialog and uploads the chosen image. `false` when
  /// cancelled or failed.
  Future<bool> pickAndUpload() async {
    if (_busy) return false;
    final image = await ref.read(imageFilePickerProvider).pick();
    if (image == null || !ref.mounted) return false;
    return _run(AvatarAction.uploading, (repo) => repo.uploadAvatar(image));
  }

  Future<bool> remove() =>
      _run(AvatarAction.removing, (repo) => repo.removeAvatar());

  Future<bool> _run(
    AvatarAction action,
    Future<User> Function(SettingsRepository) call,
  ) async {
    if (_busy) return false;
    state = AsyncData(action);
    final result = await AsyncValue.guard(
      () => call(ref.read(settingsRepositoryProvider)),
    );
    if (!ref.mounted) return false;
    switch (result) {
      case AsyncData(:final value):
        ref.read(sessionControllerProvider.notifier).updated(value);
        state = const AsyncData(AvatarAction.idle);
        return true;
      case AsyncError(:final error, :final stackTrace):
        // An AsyncError keeps the previous value: make that `idle`, or
        // the buttons would stay busy.
        state = const AsyncData(AvatarAction.idle);
        state = AsyncError(error, stackTrace);
      default:
    }
    return false;
  }
}

/// The signed-in account's sessions (current first). Refreshes itself when
/// the socket says the list changed (sign-in elsewhere, session ended).
@riverpod
class Sessions extends _$Sessions {
  @override
  Future<List<Session>> build() async {
    final sub = ref.watch(inboxSocketProvider).events.listen((event) {
      if (event is SessionsChanged) ref.invalidateSelf();
    });
    ref.onDispose(sub.cancel);
    return ref.watch(settingsRepositoryProvider).sessions();
  }

  /// Drops the sessions matching [gone] from the list without a refetch (after a revoke).
  void _without(bool Function(Session s) gone) {
    final list = state.value;
    if (list != null) state = AsyncData([...list.where((s) => !gone(s))]);
  }
}

/// Ends sessions from this device. Returns `null` on success, or the error
/// for the view to toast.
@riverpod
class SessionRevokeController extends _$SessionRevokeController {
  @override
  FutureOr<void> build() {}

  Future<Object?> revoke(int id) =>
      _run((repo) => repo.revokeSession(id), (s) => s.id == id);

  /// Signs out every session but this one.
  Future<Object?> revokeOthers() =>
      _run((repo) => repo.revokeOtherSessions(), (s) => !s.current);

  Future<Object?> _run(
    Future<Object?> Function(SettingsRepository) call,
    bool Function(Session s) gone,
  ) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => call(ref.read(settingsRepositoryProvider)),
    );
    if (!ref.mounted) return result.error;
    state = result.hasError
        ? AsyncError(result.error!, result.stackTrace!)
        : const AsyncData(null);
    if (result.hasError) return result.error;
    ref.read(sessionsProvider.notifier)._without(gone);
    return null;
  }
}
