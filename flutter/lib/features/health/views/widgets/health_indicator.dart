import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../controllers/health_controller.dart';
import '../../models/health_status.dart';

/// Compact server-status pill. Tooltip explains the state; tapping it
/// re-checks.
class HealthIndicator extends ConsumerWidget {
  const HealthIndicator({super.key, this.compact = false});

  /// Dot only, no label.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthControllerProvider);
    final colors = context.colors;

    final (color, label, tip) = switch (health) {
      AsyncData(:final value) => switch (value.state) {
        HealthState.healthy => (
          colors.success,
          'All systems normal',
          'API and database are up',
        ),
        HealthState.degraded => (
          colors.warning,
          'Degraded',
          'API is up, but the database is unavailable',
        ),
        HealthState.unreachable => (
          colors.destructive,
          'Offline',
          "Can't reach the API",
        ),
      },
      _ => (colors.mutedForeground, 'Checking…', 'Checking server status'),
    };

    return ShadTooltip(
      builder: (_) => Text('$tip · click to re-check'),
      child: ShadButton.ghost(
        size: ShadButtonSize.sm,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        onPressed: health.isLoading
            ? null
            : () => ref.read(healthControllerProvider.notifier).recheck(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulseDot(color: color, pulsing: health.isLoading),
            if (!compact) ...[
              Gap.sm,
              Text(
                label,
                style: context.text.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.color, required this.pulsing});

  final Color color;
  final bool pulsing;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
        ],
      ),
    );
    if (!pulsing) return dot;
    return dot
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 1, end: 0.3, duration: 700.ms);
  }
}
