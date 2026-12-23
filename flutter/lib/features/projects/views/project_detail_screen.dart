import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/state_views.dart';
import '../../attachments/views/widgets/attachment_tile.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../../tasks/models/task_requests.dart';
import '../../tasks/views/widgets/task_board.dart';
import '../../tasks/views/widgets/task_form_dialog.dart';
import '../../team/views/widgets/confirm_delete.dart';
import '../controllers/projects_controllers.dart';
import '../models/project.dart';
import 'widgets/project_card.dart';
import 'widgets/project_form_dialog.dart';

final _dateFormat = DateFormat.yMMMd();

/// One project: its details (edit/delete) and its task board.
class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final int projectId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    final ok = await confirmDelete(
      context,
      title: 'Delete ${project.name}?',
      message:
          'The project and all of its tasks will be removed. This cannot be '
          'undone.',
    );
    if (!ok || !context.mounted) return;
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(projectDeleteControllerProvider.notifier)
        .delete(project.id);
    if (error != null) {
      toaster.apiError(error);
      return;
    }
    toaster.success('${project.name} deleted');
    if (context.mounted) const ProjectsRoute().go(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    final canEdit = user?.can(Permission.projectsUpdate) ?? false;
    final canDelete = user?.can(Permission.projectsDelete) ?? false;
    final canAddTask = user?.can(Permission.tasksCreate) ?? false;

    // Watched so the (auto-dispose) controller lives through a delete.
    final deleting = ref.watch(projectDeleteControllerProvider).isLoading;
    final provider = projectDetailProvider(projectId);
    final project = ref.watch(provider);
    final compact = context.screenSize == ScreenSize.compact;
    final pad = compact ? AppSpacing.lg : AppSpacing.xxl;

    final back = Align(
      alignment: Alignment.centerLeft,
      child: ShadButton.ghost(
        size: ShadButtonSize.sm,
        leading: const Icon(LucideIcons.arrowLeft, size: 16),
        onPressed: () => const ProjectsRoute().go(context),
        child: const Text('Projects'),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          back,
          Gap.sm,
          switch (project) {
            AsyncError(:final error)
                when error is ApiException &&
                    error.kind == ApiErrorKind.notFound =>
              EmptyState(
                icon: LucideIcons.folderX,
                title: 'Project not found',
                message: 'It may have been deleted.',
                action: ShadButton(
                  onPressed: () => const ProjectsRoute().go(context),
                  child: const Text('Back to projects'),
                ),
              ),
            AsyncError(:final error) => ErrorView.fromError(
              error,
              onRetry: () => ref.invalidate(provider),
            ),
            AsyncValue(:final value?) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  project: value,
                  onEdit: canEdit
                      ? () => showProjectDialog(context, project: value)
                      : null,
                  canDelete: canDelete,
                  onDelete: deleting
                      ? null
                      : () => _delete(context, ref, value),
                  onAddTask: canAddTask
                      ? () => showTaskDialog(context, projectId: value.id)
                      : null,
                ),
                if (value.attachments.isNotEmpty) ...[
                  Gap.lg,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final a in value.attachments)
                        AttachmentTile(
                          key: ValueKey('attachment-${a.id}'),
                          attachment: a,
                        ),
                    ],
                  ),
                ],
                Gap.xl,
                TaskBoardView(
                  filter: TaskFilter(projectId: value.id),
                  projectId: value.id,
                  showProject: false,
                ),
              ],
            ),
            _ => const Padding(
              padding: EdgeInsets.all(AppSpacing.xxl),
              child: LoadingView(message: 'Loading project…'),
            ),
          },
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.project,
    required this.onEdit,
    required this.canDelete,
    required this.onDelete,
    required this.onAddTask,
  });

  final Project project;

  /// `null` = no permission: the button is hidden (same for [onAddTask]).
  final VoidCallback? onEdit;
  final bool canDelete;
  final VoidCallback? onDelete;
  final VoidCallback? onAddTask;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final overdue = p.isOverdue(DateTime.now());
    final start = p.startDate == null ? null : _dateFormat.format(p.startDate!);
    final due = p.dueDate == null ? null : _dateFormat.format(p.dueDate!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(status: p.status),
                      Gap.sm,
                      PriorityBadge(priority: p.priority),
                    ],
                  ),
                  Gap.sm,
                  Text(
                    p.name,
                    style: context.text.h2.copyWith(letterSpacing: -0.8),
                  ),
                  if (p.description case final d?) ...[
                    Gap.xs,
                    Text(d, style: context.text.muted),
                  ],
                ],
              ),
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (onEdit != null)
                  ShadButton.outline(
                    leading: const Icon(LucideIcons.pencil, size: 16),
                    onPressed: onEdit,
                    child: const Text('Edit'),
                  ),
                if (canDelete)
                  ShadButton.outline(
                    leading: Icon(
                      LucideIcons.trash2,
                      size: 16,
                      color: context.colors.destructive,
                    ),
                    onPressed: onDelete,
                    child: const Text('Delete'),
                  ),
                if (onAddTask != null)
                  ShadButton(
                    leading: const Icon(LucideIcons.plus, size: 16),
                    onPressed: onAddTask,
                    child: const Text('New task'),
                  ),
              ],
            ),
          ],
        ),
        Gap.lg,
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.sm,
          children: [
            _Fact(
              icon: LucideIcons.building2,
              text: p.department?.name ?? 'No department',
            ),
            _Fact(
              icon: LucideIcons.userRound,
              text: p.lead == null ? 'No lead' : 'Led by ${p.lead!.name}',
            ),
            _Fact(
              icon: overdue ? LucideIcons.calendarX : LucideIcons.calendar,
              text: switch ((start, due)) {
                (null, null) => 'No dates',
                (final s?, null) => 'Starts $s',
                (null, final d?) => overdue ? 'Overdue · due $d' : 'Due $d',
                (final s?, final d?) =>
                  overdue ? 'Overdue · $s → $d' : '$s → $d',
              },
              color: overdue ? context.colors.destructive : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.colors.mutedForeground;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c),
        Gap.sm,
        Text(text, style: context.text.small.copyWith(color: c)),
      ],
    );
  }
}
