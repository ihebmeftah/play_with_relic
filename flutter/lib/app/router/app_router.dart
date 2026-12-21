import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/controllers/session_controller.dart';
import '../di/injection.dart';
import 'auth_redirect.dart';
import 'not_found_screen.dart';
import 'routes.dart';

part 'app_router.g.dart';

/// The app's [GoRouter]. Re-evaluates [authRedirect] whenever the session
/// changes, so sign-in/out navigation happens here, not in screens.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: const HomeRoute().location,
    refreshListenable: refresh,
    routes: $appRoutes,
    redirect: (context, state) =>
        authRedirect(ref.read(sessionControllerProvider), state.uri),
    errorBuilder: (context, state) => NotFoundScreen(path: state.uri.path),
  );
  ref.onDispose(router.dispose);
  return router;
}
