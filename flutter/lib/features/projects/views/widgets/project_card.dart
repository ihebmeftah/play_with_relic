import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../models/project.dart';

final _dateFormat = DateFormat.yMMMd();

/// One project in the grid: status, priority, description, department,
/// lead and dates, with edit/delete actions.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onEdit,
    required this.onDelete,
    this.canEdit = true,
    this.canDelete = true,
    this.onOpen,
  });

  final Project project;

  /// Tapping the card (outside its buttons) opens the project.
  final VoidCallback? onOpen;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  /// Whether the edit / delete buttons are shown (caller's permissions).
  final bool canEdit;
  final bool canDelete;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final overdue = p.isOverdue(DateTime.now());

    return MouseRegion(
      cursor: onOpen == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(onTap: onOpen, child: _card(context, p, overdue)),
    );
  }

  Widget _card(BuildContext context, Project p, bool overdue) {
    return ShadCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(status: p.status),
              Gap.sm,
              PriorityBadge(priority: p.priority),
              const Spacer(),
              if (canEdit)
                ShadTooltip(
                  builder: (_) => const Text('Edit'),
                  child: ShadIconButton.ghost(
                    icon: const Icon(LucideIcons.pencil, size: 16),
                    width: 32,
                    height: 32,
                    onPressed: onEdit,
                  ),
                ),
              if (canDelete)
                ShadTooltip(
                  builder: (_) => const Text('Delete'),
                  child: ShadIconButton.ghost(
                    icon: Icon(
                      LucideIcons.trash2,
                      size: 16,
                      color: context.colors.destructive,
                    ),
                    width: 32,
                    height: 32,
                    onPressed: onDelete,
                  ),
                ),
            ],
          ),
          Gap.md,
          Text(
            p.name,
            style: context.text.large,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Gap.xs,
          SizedBox(
            height: 40,
            child: Text(
              p.description ?? 'No description',
              style: context.text.muted,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Gap.md,
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          Gap.md,
          _Meta(
            icon: LucideIcons.building2,
            text: p.department?.name ?? 'No department',
            muted: p.department == null,
          ),
          Gap.xs,
          _Meta(
            icon: LucideIcons.userRound,
            text: p.lead?.name ?? 'No lead',
            muted: p.lead == null,
          ),
          Gap.xs,
          _Meta(
            icon: overdue ? LucideIcons.calendarX : LucideIcons.calendar,
            text: _dates(p, overdue),
            muted: p.startDate == null && p.dueDate == null,
            color: overdue ? context.colors.destructive : null,
          ),
        ],
      ),
    );
  }

  static String _dates(Project p, bool overdue) {
    final start = p.startDate == null ? null : _dateFormat.format(p.startDate!);
    final due = p.dueDate == null ? null : _dateFormat.format(p.dueDate!);
    return switch ((start, due)) {
      (null, null) => 'No dates',
      (final s?, null) => 'Starts $s',
      (null, final d?) => overdue ? 'Overdue · due $d' : 'Due $d',
      (final s?, final d?) => overdue ? 'Overdue · $s → $d' : '$s → $d',
    };
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.icon,
    required this.text,
    this.muted = false,
    this.color,
  });

  final IconData icon;
  final String text;
  final bool muted;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c =
        color ??
        (muted ? context.colors.mutedForeground : context.colors.foreground);
    return Row(
      children: [
        Icon(icon, size: 14, color: c),
        Gap.sm,
        Expanded(
          child: Text(
            text,
            style: context.text.small.copyWith(color: c),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Colored dot + label for a [ProjectStatus].
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (status) {
      ProjectStatus.planning => colors.info,
      ProjectStatus.active => colors.success,
      ProjectStatus.onHold => colors.warning,
      ProjectStatus.cancelled => colors.destructive,
      ProjectStatus.completed ||
      ProjectStatus.unknown => colors.mutedForeground,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: context.text.small.copyWith(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Badge for a [ProjectPriority]; `urgent` stands out.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final ProjectPriority priority;

  @override
  Widget build(BuildContext context) => switch (priority) {
    ProjectPriority.urgent => ShadBadge.destructive(
      child: Text(priority.label),
    ),
    ProjectPriority.high => ShadBadge(child: Text(priority.label)),
    _ => ShadBadge.outline(child: Text(priority.label)),
  };
}
