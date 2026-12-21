import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/health/controllers/health_controller.dart';
import '../features/health/models/health_status.dart';
import 'di/core_providers.dart';
import 'router/app_router.dart';
import 'theme_mode_controller.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    // First open: ping GET /health right away and report problems
    // without blocking the UI.
    ref.listenManual(
      healthControllerProvider,
      _onHealth,
      fireImmediately: true,
    );
  }

  void _onHealth(
    AsyncValue<HealthStatus>? previous,
    AsyncValue<HealthStatus> next,
  ) {
    if (next is! AsyncData<HealthStatus>) return;
    final toaster = ref.read(toasterProvider);
    final recheck = ref.read(healthControllerProvider.notifier).recheck;
    final wasHealthy = previous?.value?.state == HealthState.healthy;

    switch (next.value.state) {
      case HealthState.healthy:
        // Only announce recovery, not the normal case.
        if (previous?.value != null && !wasHealthy) {
          toaster.success(
            'Back online',
            description: 'The server is reachable again.',
          );
        }
      case HealthState.degraded:
        toaster.warning(
          'Service degraded',
          description: 'The API is up but its database is unavailable. Some actions may fail.',
          actionLabel: 'Re-check',
          onAction: recheck,
        );
      case HealthState.unreachable:
        toaster.error(
          "Can't reach the server",
          description: "You can keep browsing; we'll retry when you ask.",
          actionLabel: 'Retry',
          onAction: recheck,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final env = ref.watch(appEnvProvider);

    return ShadApp.router(
      title: env.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      themeCurve: Curves.easeOut,
    );
  }
}
