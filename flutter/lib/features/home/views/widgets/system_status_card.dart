import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../health/controllers/health_controller.dart';
import '../../../health/models/health_status.dart';

/// API + database status from `GET /health`.
class SystemStatusCard extends ConsumerWidget {
  const SystemStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthControllerProvider);
    final env = ref.watch(appEnvProvider);
    final colors = context.colors;
    final status = health.value;

    Color dot(bool? up) => up == null
        ? colors.mutedForeground
        : up
        ? colors.success
        : colors.destructive;

    final apiUp = switch (status?.state) {
      null => null,
      HealthState.unreachable => false,
      _ => true,
    };
    final dbUp = switch (status?.database) {
      'up' => true,
      'down' => false,
      _ => apiUp == false ? false : null,
    };

    return ShadCard(
      title: Row(
        children: [
          const Expanded(child: Text('System status')),
          ShadIconButton.ghost(
            width: 32,
            height: 32,
            iconSize: 16,
            icon: health.isLoading
                ? const AppSpinner(size: 14)
                : const Icon(LucideIcons.refreshCw),
            onPressed: health.isLoading
                ? null
                : () => ref.read(healthControllerProvider.notifier).recheck(),
          ),
        ],
      ),
      description: Text(env.apiBaseUrl, overflow: TextOverflow.ellipsis),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Column(
          children: [
            _ServiceRow(label: 'API server', color: dot(apiUp), up: apiUp),
            _ServiceRow(label: 'Database', color: dot(dbUp), up: dbUp),
            if (status?.uptimeSeconds case final uptime?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.timer,
                      size: 14,
                      color: colors.mutedForeground,
                    ),
                    Gap.sm,
                    Text(
                      'Up for ${formatUptime(uptime)}',
                      style: context.text.muted.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.label, required this.color, this.up});

  final String label;
  final Color color;
  final bool? up;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Gap.md,
          Expanded(child: Text(label, style: context.text.small)),
          Text(switch (up) {
            true => 'Operational',
            false => 'Unavailable',
            null => 'Checking…',
          }, style: context.text.small.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// `93784` → `1d 2h 3m`.
String formatUptime(int seconds) {
  final d = Duration(seconds: seconds);
  final parts = <String>[
    if (d.inDays > 0) '${d.inDays}d',
    if (d.inHours % 24 > 0) '${d.inHours % 24}h',
    if (d.inMinutes % 60 > 0) '${d.inMinutes % 60}m',
  ];
  return parts.isEmpty ? '${d.inSeconds}s' : parts.join(' ');
}
