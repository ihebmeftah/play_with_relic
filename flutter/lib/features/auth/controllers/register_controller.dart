import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/auth_requests.dart';
import 'session_controller.dart';

part 'register_controller.g.dart';

/// Submit state of the registration form.
@riverpod
class RegisterController extends _$RegisterController {
  @override
  FutureOr<void> build() {}

  /// Creates the account, then signs in with the same credentials so the
  /// user lands in the app. Returns `true` on success.
  Future<bool> submit(RegisterRequest request) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await AsyncValue.guard(() async {
      await repo.register(request);
      return repo.login(
        LoginRequest(email: request.email, password: request.password),
      );
    });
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
