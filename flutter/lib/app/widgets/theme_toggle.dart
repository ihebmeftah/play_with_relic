import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/theme_extensions.dart';
import '../theme_mode_controller.dart';

/// Sun/moon button that flips light ↔ dark.
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDark;
    return ShadTooltip(
      builder: (_) => Text(isDark ? 'Light mode' : 'Dark mode'),
      child: ShadIconButton.ghost(
        iconSize: 18,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, a) => RotationTransition(
            turns: Tween<double>(begin: 0.75, end: 1).animate(a),
            child: FadeTransition(opacity: a, child: child),
          ),
          child: Icon(
            isDark ? LucideIcons.sun : LucideIcons.moon,
            key: ValueKey(isDark),
          ),
        ),
        onPressed: () => ref
            .read(themeModeControllerProvider.notifier)
            .toggle(isDarkNow: isDark),
      ),
    );
  }
}
