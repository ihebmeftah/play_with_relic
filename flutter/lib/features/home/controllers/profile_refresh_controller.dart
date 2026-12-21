import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/controllers/session_controller.dart';

part 'profile_refresh_controller.g.dart';

/// Submit state of "refresh profile" (`GET /auth/me`) on the dashboard.
@riverpod
class ProfileRefreshController extends _$ProfileRefreshController {
  @override
  FutureOr<void> build() {}

  Future<void> refresh() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(sessionControllerProvider.notifier).refreshProfile(),
    );
    if (ref.mounted) state = result;
  }
}
