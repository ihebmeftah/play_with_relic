import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/auth_requests.dart';
import 'session_controller.dart';

part 'register_controller.g.dart';

/// Submit state of the registration form.
@riverpod
class RegisterController extends _$RegisterController {
  @override
  FutureOr<void> build() {}

  /// Creates the account (the API returns a token, so the user is signed
  /// in straight away). Returns `true` on success.
  Future<bool> submit(RegisterRequest request) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.register(request));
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
