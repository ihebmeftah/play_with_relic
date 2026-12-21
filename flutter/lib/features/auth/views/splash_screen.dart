import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/state_views.dart';
import '../controllers/session_controller.dart';

/// Shown while the session is restored on startup. If restoring fails
/// (offline, server down) it offers a retry instead of a dead end.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final controller = ref.read(sessionControllerProvider.notifier);

    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (session) {
          AsyncError(:final error) => ErrorView.fromError(
            error,
            key: const ValueKey('error'),
            onRetry: controller.retryRestore,
            secondaryAction: ShadButton.outline(
              onPressed: controller.signOut,
              child: const Text('Use another account'),
            ),
          ),
          _ => Column(
            key: const ValueKey('loading'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 44, showName: false)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1, end: 1.06, duration: 900.ms),
              Gap.xl,
              const AppSpinner(size: 18),
            ],
          ),
        },
      ),
    );
  }
}
