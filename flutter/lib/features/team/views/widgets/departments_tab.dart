import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/state_views.dart';
import '../../controllers/team_controllers.dart';
import '../../models/department.dart';
import 'confirm_delete.dart';
import 'department_form_dialog.dart';

/// Departments tab: list with member counts, add/edit/delete.
class DepartmentsTab extends ConsumerWidget {
  const DepartmentsTab({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Department d,
  ) async {
    final members = d.userCount == 1 ? '1 user' : '${d.userCount} users';
    final ok = await confirmDelete(
      context,
      title: 'Delete ${d.name}?',
      message: d.userCount == 0
          ? 'This cannot be undone.'
          : '$members will be kept, without a department. '
                'This cannot be undone.',
    );
    if (!ok) return;
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(teamDeleteControllerProvider.notifier)
        .deleteDepartment(d.id);
    if (error != null) {
      toaster.apiError(error);
    } else {
      toaster.success('${d.name} deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watched so the (auto-dispose) controller lives through a delete.
    final deleting = ref.watch(teamDeleteControllerProvider).isLoading;
    final departments = ref.watch(departmentsProvider);
    final add = ShadButton(
      leading: const Icon(LucideIcons.plus, size: 16),
      onPressed: () => showDepartmentDialog(context),
      child: const Text('Add department'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerRight, child: add),
        Gap.lg,
        switch (departments) {
          AsyncData(:final value) when value.isEmpty => EmptyState(
            icon: LucideIcons.building2,
            title: 'No departments yet',
            message: 'Create departments to group your users.',
            action: add,
          ),
          AsyncData(:final value) => ShadCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, d) in value.indexed) ...[
                  if (i > 0)
                    const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                  _DepartmentRow(
                    department: d,
                    onEdit: () => showDepartmentDialog(context, department: d),
                    onDelete: deleting ? null : () => _delete(context, ref, d),
                  ),
                ],
              ],
            ),
          ),
          AsyncError(:final error) => ErrorView.fromError(
            error,
            onRetry: () => ref.invalidate(departmentsProvider),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: LoadingView(message: 'Loading departments…'),
          ),
        },
      ],
    );
  }
}

class _DepartmentRow extends StatelessWidget {
  const _DepartmentRow({
    required this.department,
    required this.onEdit,
    required this.onDelete,
  });

  final Department department;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final count = department.userCount;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.muted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(LucideIcons.building2, size: 16),
          ),
          Gap.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  department.name,
                  style: context.text.large,
                  overflow: TextOverflow.ellipsis,
                ),
                if (department.description != null)
                  Text(
                    department.description!,
                    style: context.text.muted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Gap.md,
          ShadBadge.secondary(
            child: Text(count == 1 ? '1 user' : '$count users'),
          ),
          Gap.sm,
          ShadTooltip(
            builder: (_) => const Text('Edit'),
            child: ShadIconButton.ghost(
              icon: const Icon(LucideIcons.pencil, size: 16),
              onPressed: onEdit,
            ),
          ),
          ShadTooltip(
            builder: (_) => const Text('Delete'),
            child: ShadIconButton.ghost(
              icon: Icon(
                LucideIcons.trash2,
                size: 16,
                color: context.colors.destructive,
              ),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}
