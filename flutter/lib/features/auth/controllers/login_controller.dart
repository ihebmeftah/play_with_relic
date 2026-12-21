import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/auth_requests.dart';
import 'session_controller.dart';

part 'login_controller.g.dart';

/// Submit state of the login form. `AsyncData` = idle/done,
/// `AsyncLoading` = submitting, `AsyncError(ApiException)` = failed.
@riverpod
class LoginController extends _$LoginController {
  @override
  FutureOr<void> build() {}

  /// Returns `true` on success. On success the session updates and the
  /// router moves to the app.
  Future<bool> submit(LoginRequest request) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).login(request),
    );
    if (!ref.mounted) return false;

    switch (result) {
      case AsyncData(:final value):
        state = const AsyncData(null);
        ref.read(sessionControllerProvider.notifier).signedIn(value);
        return true;
      case AsyncError(:final error, :final stackTrace):
        state = AsyncError(error, stackTrace);
        return false;
      default:
        return false;
    }
  }
}
