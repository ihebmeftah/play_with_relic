import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/di/injection.dart';
import '../../../core/network/auth_events.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';

part 'session_controller.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => getIt<AuthRepository>();

/// What the signed-in account may do (`User.accessKey`), value-equal.
/// Providers whose data the API filters by permission watch it, so they
/// refetch when the admin changes this account's permissions.
@Riverpod(keepAlive: true)
String? access(Ref ref) =>
    ref.watch(sessionControllerProvider).value?.accessKey;

/// The signed-in user: `AsyncData(null)` = signed out,
/// `AsyncData(user)` = signed in, `AsyncLoading` = restoring on startup,
/// `AsyncError` = couldn't restore (e.g. offline).
///
/// The router redirects from this state, so screens never navigate on
/// sign-in/out themselves.
@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  @override
  Future<User?> build() async {
    final sub = ref
        .watch(authEventBusProvider)
        .stream
        .where((e) => e == AuthEvent.sessionExpired)
        .listen((_) => _onSessionExpired());
    ref.onDispose(sub.cancel);

    return ref.watch(authRepositoryProvider).restoreSession();
  }

  /// Called by the login flow after a successful login.
  void signedIn(User user) => state = AsyncData(user);

  /// Replaces the signed-in user after a profile change (name, email,
  /// photo) that returned the updated account. Ignored when signed out.
  void updated(User user) {
    if (state.value?.id == user.id && state.value?.role == user.role) {
      state = AsyncData(user);
    }
  }

  /// Re-fetches `/auth/me` (e.g. after a profile change) without flashing
  /// a loading state.
  Future<void> refreshProfile() async {
    final user = await ref.read(authRepositoryProvider).me();
    if (ref.mounted) state = AsyncData(user);
  }

  /// Retries a failed restore (from the splash error view).
  Future<void> retryRestore() async {
    state = const AsyncLoading<User?>();
    state = await AsyncValue.guard(
      ref.read(authRepositoryProvider).restoreSession,
    );
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> _onSessionExpired() async {
    if (state.value == null) return;
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
    ref
        .read(toasterProvider)
        .warning(
          'Session expired',
          description: 'Please sign in again to continue.',
        );
  }
}
