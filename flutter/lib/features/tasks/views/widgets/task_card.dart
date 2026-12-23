import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../models/task.dart';

final _dateFormat = DateFormat.MMMd();

/// One card on the board: priority, title, description, project (when
/// [showProject]), assignee and due date. Tap to open it.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.showProject,
    this.onTap,
  });

  final Task task;
  final bool showProject;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = task;
    final colors = context.colors;
    final overdue = t.isOverdue(DateTime.now());
    final done = t.status == TaskStatus.done;

    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: ShadCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TaskPriorityBadge(priority: t.priority),
                  const Spacer(),
                  if (t.assignee case final a?)
                    ShadTooltip(
                      builder: (_) => Text(a.name),
                      child: _Initials(name: a.name),
                    ),
                ],
              ),
              Gap.sm,
              Text(
                t.title,
                style: context.text.p.copyWith(
                  fontWeight: FontWeight.w600,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? colors.mutedForeground : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (t.description case final d?) ...[
                Gap.xs,
                Text(
                  d,
                  style: context.text.muted.copyWith(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if ((showProject && t.project != null) ||
                  t.dueDate != null ||
                  t.attachments.isNotEmpty) ...[
                Gap.sm,
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (showProject && t.project != null)
                      _Meta(
                        icon: LucideIcons.folderKanban,
                        text: t.project!.name,
                      ),
                    if (t.dueDate case final due?)
                      _Meta(
                        icon: overdue
                            ? LucideIcons.calendarX
                            : LucideIcons.calendar,
                        text: _dateFormat.format(due),
                        color: overdue ? colors.destructive : null,
                      ),
                    if (t.attachments.isNotEmpty)
                      _Meta(
                        icon: LucideIcons.paperclip,
                        text: '${t.attachments.length}',
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.colors.mutedForeground;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: context.text.small.copyWith(color: c, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.secondary,
        shape: BoxShape.circle,
      ),
      child: Text(initials, style: context.text.small.copyWith(fontSize: 10)),
    );
  }
}

/// Badge for a [TaskPriority]; `urgent` stands out.
class TaskPriorityBadge extends StatelessWidget {
  const TaskPriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) => switch (priority) {
    TaskPriority.urgent => ShadBadge.destructive(child: Text(priority.label)),
    TaskPriority.high => ShadBadge(child: Text(priority.label)),
    _ => ShadBadge.outline(child: Text(priority.label)),
  };
}

/// Accent color of a board column.
Color taskStatusColor(BuildContext context, TaskStatus status) {
  final colors = context.colors;
  return switch (status) {
    TaskStatus.todo => colors.mutedForeground,
    TaskStatus.inProgress => colors.info,
    TaskStatus.inReview => colors.warning,
    TaskStatus.done => colors.success,
    TaskStatus.unknown => colors.mutedForeground,
  };
}
