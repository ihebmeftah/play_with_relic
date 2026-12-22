import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/info_note.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../../projects/views/widgets/project_form_dialog.dart';
import '../../tasks/models/task.dart';
import '../controllers/dashboard_controllers.dart';
import '../models/dashboard.dart';
import 'widgets/dashboard_cards.dart';
import 'widgets/profile_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/system_status_card.dart';

/// Dashboard: live counters, focus list, open projects and team summary
/// from `GET /dashboard` (scoped by the account's permissions), refreshed
/// every minute and after changes made here.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static String greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    final dashboard = ref.watch(dashboardProvider);
    final size = context.screenSize;
    final now = DateTime.now();
    final pad = size == ScreenSize.compact ? AppSpacing.lg : AppSpacing.xxl;
    final canCreateProject = user?.can(Permission.projectsCreate) ?? false;
    final canCreateTask = user?.can(Permission.tasksCreate) ?? false;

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
            ShadTooltip(
              builder: (_) => const Text('Refresh'),
              child: ShadIconButton.outline(
                iconSize: 16,
                icon: dashboard.isLoading
                    ? const AppSpinner(size: 14)
                    : const Icon(LucideIcons.refreshCw),
                onPressed: dashboard.isLoading
                    ? null
                    : () => ref.invalidate(dashboardProvider),
              ),
            ),
            if (canCreateProject)
              ShadButton.outline(
                leading: const Icon(LucideIcons.folderPlus, size: 16),
                onPressed: () async {
                  await showProjectDialog(context);
                  ref.invalidate(dashboardProvider);
                },
                child: const Text('New project'),
              ),
            if (canCreateTask)
              ShadButton(
                leading: const Icon(LucideIcons.plus, size: 16),
                onPressed: () => openTaskFromDashboard(context, ref),
                child: const Text('New task'),
              ),
          ],
        ),
      ],
    );

    final Widget body = switch (dashboard) {
      AsyncValue(:final value?) => _DashboardBody(dashboard: value, size: size),
      AsyncError(:final error) => ErrorView.fromError(
        error,
        onRetry: () => ref.invalidate(dashboardProvider),
      ),
      _ => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: LoadingView(message: 'Loading your dashboard…'),
      ),
    };

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, Gap.xxl, body],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.dashboard, required this.size});

  final Dashboard dashboard;
  final ScreenSize size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = dashboard.tasks;
    final inReview = t.count(TaskStatus.inReview);
    final stats = [
      StatCard(
        label: dashboard.allTasks ? 'Total tasks' : 'My tasks',
        value: '${t.total}',
        icon: LucideIcons.listTodo,
        color: colors.primary,
        caption: dashboard.allTasks
            ? 'Across ${dashboard.projects.total} projects'
            : 'Assigned to you',
      ),
      StatCard(
        label: 'In progress',
        value: '${t.count(TaskStatus.inProgress)}',
        icon: LucideIcons.loader,
        color: colors.info,
        caption: inReview == 0 ? 'Being worked on' : '+ $inReview in review',
      ),
      StatCard(
        label: 'Completed',
        value: '${t.completedThisWeek}',
        icon: LucideIcons.circleCheckBig,
        color: colors.success,
        caption: 'This week · ${t.count(TaskStatus.done)} done in total',
      ),
      StatCard(
        label: 'Overdue',
        value: '${t.overdue}',
        icon: LucideIcons.alarmClock,
        color: t.overdue > 0 ? colors.destructive : colors.warning,
        caption: t.dueToday == 0
            ? 'Nothing due today'
            : '${t.dueToday} due today',
      ),
    ];

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FocusCard(dashboard: dashboard),
        Gap.xl,
        ActiveProjectsCard(dashboard: dashboard),
      ],
    );
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskBreakdownCard(dashboard: dashboard),
        if (dashboard.team case final team?) ...[
          Gap.xl,
          TeamSummaryCard(team: team),
        ],
        Gap.xl,
        const ProfileCard(),
        Gap.xl,
        const SystemStatusCard(),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!dashboard.allTasks) ...[
          const InfoNote('Showing the tasks assigned to you.'),
          Gap.lg,
        ],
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
              Expanded(flex: 2, child: main),
              Gap.xl,
              Expanded(child: side),
            ],
          )
        else ...[
          main,
          Gap.xl,
          side,
        ],
      ],
    );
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
