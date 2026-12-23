import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/permission.dart';
import '../../controllers/tasks_controllers.dart';
import '../../models/task.dart';
import '../../models/task_requests.dart';
import 'task_card.dart';
import 'task_form_dialog.dart';

/// Kanban board: one column per [TaskStatus]. Drag a card onto another
/// column to change its status (saved at once, reverted with a toast on
/// error). Tap a card to edit it; `+` in a column header adds a task there.
class TaskBoardView extends ConsumerWidget {
  const TaskBoardView({
    super.key,
    required this.filter,
    this.projectId,
    this.showProject = true,
  });

  final TaskFilter filter;

  /// Preselected project for tasks added from this board.
  final int? projectId;

  /// Show each card's project (off on a project's own board).
  final bool showProject;

  static const _columnWidth = 280.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = taskBoardProvider(filter);
    final board = ref.watch(provider);
    final user = ref.watch(sessionControllerProvider).value;
    final canCreate = user?.can(Permission.tasksCreate) ?? false;
    final canUpdate = user?.can(Permission.tasksUpdate) ?? false;
    final canOpen = canUpdate || (user?.can(Permission.tasksDelete) ?? false);
    final compact = context.screenSize == ScreenSize.compact;

    Future<void> move(Task task, TaskStatus status) async {
      final error = await ref.read(provider.notifier).move(task, status);
      if (error != null) {
        ref.read(toasterProvider).apiError(error, title: 'Could not move task');
      }
    }

    return switch (board) {
      AsyncError(:final error) => ErrorView.fromError(
        error,
        onRetry: () => ref.invalidate(provider),
      ),
      AsyncValue(:final value?) => LayoutBuilder(
        builder: (context, constraints) {
          const gap = AppSpacing.md;
          final statuses = TaskStatus.columns;
          Widget column(TaskStatus s) => _BoardColumn(
            status: s,
            tasks: [
              for (final t in value)
                if (t.status == s) t,
            ],
            showProject: showProject,
            longPress: compact,
            draggable: canUpdate,
            canOpen: canOpen,
            onMove: move,
            onAdd: canCreate
                ? () => showTaskDialog(context, status: s, projectId: projectId)
                : null,
          );

          final fits =
              constraints.maxWidth >=
              statuses.length * 240 + gap * (statuses.length - 1);
          if (fits) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in statuses.indexed) ...[
                  if (i > 0) const SizedBox(width: gap),
                  Expanded(child: column(s)),
                ],
              ],
            );
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in statuses.indexed) ...[
                  if (i > 0) const SizedBox(width: gap),
                  SizedBox(width: _columnWidth, child: column(s)),
                ],
              ],
            ),
          );
        },
      ),
      _ => const Padding(
        padding: EdgeInsets.all(AppSpacing.xxl),
        child: LoadingView(message: 'Loading tasks…'),
      ),
    };
  }
}

class _BoardColumn extends StatelessWidget {
  const _BoardColumn({
    required this.status,
    required this.tasks,
    required this.showProject,
    required this.longPress,
    required this.draggable,
    required this.canOpen,
    required this.onMove,
    required this.onAdd,
  });

  final TaskStatus status;
  final List<Task> tasks;
  final bool showProject;

  /// Touch-sized screens start a drag with a long press, so a plain swipe
  /// still scrolls the board.
  final bool longPress;

  /// Cards can be dragged (`tasks.update`) and opened (update or delete).
  final bool draggable;
  final bool canOpen;
  final Future<void> Function(Task, TaskStatus) onMove;

  /// `null` = no `tasks.create`: the "+" is hidden.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = taskStatusColor(context, status);

    return DragTarget<Task>(
      onWillAcceptWithDetails: (d) => d.data.status != status,
      onAcceptWithDetails: (d) => onMove(d.data, status),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return AnimatedContainer(
          key: ValueKey('board-column-${status.name}'),
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 320),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: hovering
                ? accent.withValues(alpha: 0.08)
                : colors.muted.withValues(alpha: 0.5),
            borderRadius: AppRadius.card,
            border: Border.all(
              color: hovering ? accent : colors.border,
              width: hovering ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs,
                  AppSpacing.xs,
                  0,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gap.sm,
                    Flexible(
                      child: Text(
                        status.label,
                        style: context.text.small.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Gap.sm,
                    Text('${tasks.length}', style: context.text.muted),
                    const Spacer(),
                    if (onAdd != null)
                      ShadTooltip(
                        builder: (_) => Text('Add to ${status.label}'),
                        child: ShadIconButton.ghost(
                          icon: const Icon(LucideIcons.plus, size: 16),
                          width: 28,
                          height: 28,
                          onPressed: onAdd,
                        ),
                      )
                    else
                      const SizedBox(height: 28),
                  ],
                ),
              ),
              if (tasks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(
                    hovering ? 'Drop here' : 'No tasks',
                    textAlign: TextAlign.center,
                    style: context.text.muted,
                  ),
                ),
              for (final t in tasks)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _DraggableCard(
                    task: t,
                    showProject: showProject,
                    longPress: longPress,
                    draggable: draggable,
                    // Its files must be reachable by whoever sees it.
                    canOpen: canOpen || t.attachments.isNotEmpty,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DraggableCard extends StatelessWidget {
  const _DraggableCard({
    required this.task,
    required this.showProject,
    required this.longPress,
    required this.draggable,
    required this.canOpen,
  });

  final Task task;
  final bool showProject;
  final bool longPress;
  final bool draggable;
  final bool canOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final card = TaskCard(
        key: ValueKey('task-${task.id}'),
        task: task,
        showProject: showProject,
        onTap: canOpen ? () => showTaskDialog(context, task: task) : null,
      );
      if (!draggable) return card;
      final feedback = SizedBox(
        width: constraints.maxWidth,
        child: Transform.rotate(
          angle: 0.03,
          child: Opacity(
            opacity: 0.9,
            child: TaskCard(task: task, showProject: showProject),
          ),
        ),
      );
      final dragging = Opacity(opacity: 0.35, child: card);
      return longPress
          ? LongPressDraggable<Task>(
              data: task,
              feedback: feedback,
              childWhenDragging: dragging,
              child: card,
            )
          : Draggable<Task>(
              data: task,
              feedback: feedback,
              childWhenDragging: dragging,
              child: card,
            );
    },
  );
}
