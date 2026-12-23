import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/permission.dart';
import '../../../projects/views/widgets/project_card.dart';
import '../../../tasks/models/task.dart';
import '../../../tasks/views/widgets/task_card.dart';
import '../../../tasks/views/widgets/task_form_dialog.dart';
import '../../controllers/dashboard_controllers.dart';
import '../../models/dashboard.dart';

final _dayFormat = DateFormat.MMMd();

/// Opens the task dialog from the dashboard, then reloads the overview.
Future<void> openTaskFromDashboard(
  BuildContext context,
  WidgetRef ref, {
  Task? task,
}) async {
  await showTaskDialog(context, task: task);
  ref.invalidate(dashboardProvider);
}

/// "Today's focus": open tasks that are urgent/high or due within a week.
class FocusCard extends ConsumerWidget {
  const FocusCard({super.key, required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    final canCreate = user?.can(Permission.tasksCreate) ?? false;
    final canOpen =
        (user?.can(Permission.tasksUpdate) ?? false) ||
        (user?.can(Permission.tasksDelete) ?? false);
    final focus = dashboard.focus;

    return ShadCard(
      title: Row(
        children: [
          const Expanded(child: Text("Today's focus")),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            trailing: const Icon(LucideIcons.arrowRight, size: 14),
            onPressed: () => const TasksRoute().go(context),
            child: const Text('Board'),
          ),
        ],
      ),
      description: Text(
        dashboard.allTasks
            ? 'Overdue, due this week and high-priority work.'
            : 'Your overdue, upcoming and high-priority tasks.',
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: focus.isEmpty
            ? ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 240),
                child: EmptyState(
                  icon: LucideIcons.partyPopper,
                  title: 'Nothing urgent',
                  message: dashboard.tasks.total == 0
                      ? 'No tasks yet. Due dates and priorities will show '
                            'up here.'
                      : 'No open task is overdue, due this week or high '
                            'priority.',
                  action: canCreate
                      ? ShadButton(
                          leading: const Icon(LucideIcons.plus, size: 16),
                          onPressed: () => openTaskFromDashboard(context, ref),
                          child: const Text('Create a task'),
                        )
                      : null,
                ),
              )
            : Column(
                children: [
                  for (var i = 0; i < focus.length; i++) ...[
                    if (i > 0)
                      const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                    _FocusRow(
                      task: focus[i],
                      onTap: canOpen || focus[i].attachments.isNotEmpty
                          ? () => openTaskFromDashboard(
                              context,
                              ref,
                              task: focus[i],
                            )
                          : null,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _FocusRow extends StatelessWidget {
  const _FocusRow({required this.task, this.onTap});

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = task;
    final colors = context.colors;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = t.dueDate;
    final (dueText, dueColor) = switch (due) {
      null => (null, colors.mutedForeground),
      _ when t.isOverdue(now) => (
        'Overdue · ${_dayFormat.format(due)}',
        colors.destructive,
      ),
      _ when DateTime(due.year, due.month, due.day) == today => (
        'Due today',
        colors.warning,
      ),
      _ => ('Due ${_dayFormat.format(due)}', colors.mutedForeground),
    };

    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: taskStatusColor(context, t.status),
                  shape: BoxShape.circle,
                ),
              ),
              Gap.md,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: context.text.p.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      [
                        t.status.label,
                        if (t.project case final p?) p.name,
                        if (t.assignee case final a?) a.name,
                      ].join(' · '),
                      style: context.text.muted.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Gap.sm,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TaskPriorityBadge(priority: t.priority),
                  if (dueText != null) ...[
                    Gap.xs,
                    Text(
                      dueText,
                      style: context.text.small.copyWith(
                        fontSize: 12,
                        color: dueColor,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Open projects with the progress of their tasks.
class ActiveProjectsCard extends StatelessWidget {
  const ActiveProjectsCard({super.key, required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final projects = dashboard.activeProjects;
    return ShadCard(
      title: Row(
        children: [
          const Expanded(child: Text('Active projects')),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            trailing: const Icon(LucideIcons.arrowRight, size: 14),
            onPressed: () => const ProjectsRoute().go(context),
            child: const Text('All'),
          ),
        ],
      ),
      description: Text(
        dashboard.allProjects
            ? '${dashboard.projects.total} projects in the workspace.'
            : 'Projects you lead or work on.',
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: projects.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('No open projects.', style: context.text.muted),
              )
            : Column(
                children: [for (final p in projects) _ProjectRow(project: p)],
              ),
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project});

  final DashboardProject project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ProjectDetailRoute(id: p.id).go(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.name,
                      style: context.text.p.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Gap.sm,
                  StatusPill(status: p.status),
                ],
              ),
              Gap.xs,
              ProgressBar(value: p.progress, color: context.colors.success),
              Gap.xs,
              Text(
                [
                  p.taskCount == 0
                      ? 'No tasks'
                      : '${p.doneCount}/${p.taskCount} tasks done',
                  if (p.dueDate case final d?) 'due ${_dayFormat.format(d)}',
                ].join(' · '),
                style: context.text.muted.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tasks per board column, as bars.
class TaskBreakdownCard extends StatelessWidget {
  const TaskBreakdownCard({super.key, required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final stats = dashboard.tasks;
    return ShadCard(
      title: const Text('Task breakdown'),
      description: Text(
        '${stats.total} ${dashboard.allTasks ? 'tasks' : 'tasks assigned to you'}'
        ' · ${stats.dueThisWeek} due this week',
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Column(
          children: [
            for (final s in TaskStatus.columns)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(s.label, style: context.text.small),
                    ),
                    Expanded(
                      child: ProgressBar(
                        value: stats.total == 0
                            ? 0
                            : stats.count(s) / stats.total,
                        color: taskStatusColor(context, s),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${stats.count(s)}',
                        textAlign: TextAlign.end,
                        style: context.text.small.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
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

/// Members / active / online, for admins and user managers.
class TeamSummaryCard extends StatelessWidget {
  const TeamSummaryCard({super.key, required this.team});

  final DashboardTeam team;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget figure(String label, int value, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: context.text.h3.copyWith(
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, style: context.text.muted.copyWith(fontSize: 12)),
        ],
      ),
    );

    return ShadCard(
      title: Row(
        children: [
          const Expanded(child: Text('Team')),
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            trailing: const Icon(LucideIcons.arrowRight, size: 14),
            onPressed: () => const TeamRoute().go(context),
            child: const Text('Manage'),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Row(
          children: [
            figure('Members', team.members, colors.foreground),
            figure('Active', team.active, colors.success),
            figure('Online now', team.online, colors.info),
          ],
        ),
      ),
    );
  }
}

/// Thin rounded bar filled to [value] (0..1).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.pill,
    child: Container(
      height: 6,
      color: context.colors.muted,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0, 1).toDouble(),
        child: Container(color: color),
      ),
    ),
  );
}
