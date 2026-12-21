import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import 'widgets/profile_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/system_status_card.dart';

/// Dashboard. Task data arrives with the tasks API; until then the stats
/// read zero and the focus list shows an empty state.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static String greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  void _comingSoon(WidgetRef ref) => ref
      .read(toasterProvider)
      .info(
        'Task creation is coming next',
        description: 'The tasks API is the next integration step.',
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    final size = context.screenSize;
    final now = DateTime.now();
    final pad = size == ScreenSize.compact ? AppSpacing.lg : AppSpacing.xxl;

    final header = Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.lg,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, MMMM d').format(now),
              style: context.text.muted,
            ),
            Gap.xs,
            Text(
              '${greeting(now)}, ${user?.firstName ?? 'there'}',
              style: context.text.h2.copyWith(letterSpacing: -0.8),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ShadButton.outline(
              leading: const Icon(LucideIcons.folderPlus, size: 16),
              onPressed: () => _comingSoon(ref),
              child: const Text('New project'),
            ),
            ShadButton(
              leading: const Icon(LucideIcons.plus, size: 16),
              onPressed: () => _comingSoon(ref),
              child: const Text('New task'),
            ),
          ],
        ),
      ],
    );

    final colors = context.colors;
    final stats = [
      StatCard(
        label: 'Total tasks',
        value: '0',
        icon: LucideIcons.listTodo,
        color: colors.primary,
        caption: 'Across all projects',
      ),
      StatCard(
        label: 'In progress',
        value: '0',
        icon: LucideIcons.loader,
        color: colors.info,
        caption: 'Being worked on',
      ),
      StatCard(
        label: 'Completed',
        value: '0',
        icon: LucideIcons.circleCheckBig,
        color: colors.success,
        caption: 'This week',
      ),
      StatCard(
        label: 'Overdue',
        value: '0',
        icon: LucideIcons.alarmClock,
        color: colors.warning,
        caption: 'Need attention',
      ),
    ];

    final focus = ShadCard(
      title: const Text("Today's focus"),
      description: const Text('Tasks due today and high-priority work.'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 320),
        child: EmptyState(
          icon: LucideIcons.partyPopper,
          title: 'Your board is clear',
          message:
              'Create a task to start planning. Due dates, priorities and '
              'assignees will show up here.',
          action: ShadButton(
            leading: const Icon(LucideIcons.plus, size: 16),
            onPressed: () => _comingSoon(ref),
            child: const Text('Create a task'),
          ),
        ),
      ),
    );

    const side = Column(children: [ProfileCard(), Gap.xl, SystemStatusCard()]);

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Gap.xxl,
              _ResponsiveGrid(
                columns: switch (size) {
                  ScreenSize.compact => 1,
                  ScreenSize.medium => 2,
                  ScreenSize.expanded => 4,
                },
                children: stats,
              ),
              Gap.xl,
              if (size == ScreenSize.expanded)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: focus),
                    Gap.xl,
                    const Expanded(child: side),
                  ],
                )
              else ...[
                focus,
                Gap.xl,
                side,
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}

/// Simple equal-width grid without nested scrolling.
class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final slice = children.skip(i).take(columns).toList();
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) Gap.lg,
              Expanded(
                child: j < slice.length ? slice[j] : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) Gap.lg, rows[i]],
      ],
    );
  }
}
