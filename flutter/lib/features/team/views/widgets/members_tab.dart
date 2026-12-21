import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/network/paged_response.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/state_views.dart';
import '../../controllers/team_controllers.dart';
import '../../models/department.dart';
import '../../models/team_member.dart';
import '../../models/team_requests.dart';
import 'confirm_delete.dart';
import 'member_form_dialog.dart';

/// Users tab: department filter, paginated list, add/edit/delete.
class MembersTab extends ConsumerStatefulWidget {
  const MembersTab({super.key});

  @override
  ConsumerState<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends ConsumerState<MembersTab> {
  int _page = 1;

  /// [noDepartment] = all departments.
  int _filter = noDepartment;

  int? get _departmentId => _filter == noDepartment ? null : _filter;

  Future<void> _delete(TeamMember member) async {
    final ok = await confirmDelete(
      context,
      title: 'Delete ${member.name}?',
      message: 'They will no longer be able to sign in. This cannot be undone.',
    );
    if (!ok || !mounted) return;
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(teamDeleteControllerProvider.notifier)
        .deleteMember(member.id);
    if (error != null) {
      toaster.apiError(error);
    } else {
      toaster.success('${member.name} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the (auto-dispose) controller lives through a delete.
    final deleting = ref.watch(teamDeleteControllerProvider).isLoading;
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final pageProvider = membersProvider(
      page: _page,
      departmentId: _departmentId,
    );
    final members = ref.watch(pageProvider);

    // Deleting the last item of a later page leaves it empty: step back.
    if (members case AsyncData(:final value)
        when value.data.isEmpty && _page > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _page = value.meta.totalPages);
      });
    }

    final toolbar = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ShadSelect<int>(
          initialValue: _filter,
          minWidth: 220,
          onChanged: (v) => setState(() {
            _filter = v ?? noDepartment;
            _page = 1;
          }),
          options: [
            const ShadOption(
              value: noDepartment,
              child: Text('All departments'),
            ),
            for (final d in departments)
              ShadOption(value: d.id, child: Text(d.name)),
          ],
          selectedOptionBuilder: (context, id) => Text(
            departments.where((d) => d.id == id).firstOrNull?.name ??
                'All departments',
          ),
        ),
        ShadButton(
          leading: const Icon(LucideIcons.userPlus, size: 16),
          onPressed: () => showMemberDialog(context),
          child: const Text('Add user'),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar,
        Gap.lg,
        switch (members) {
          AsyncData(:final value) when value.data.isEmpty => EmptyState(
            icon: LucideIcons.users,
            title: _departmentId == null
                ? 'No users yet'
                : 'No users in this department',
            message: 'Add users so they can sign in to your workspace.',
            action: ShadButton(
              leading: const Icon(LucideIcons.userPlus, size: 16),
              onPressed: () => showMemberDialog(context),
              child: const Text('Add user'),
            ),
          ),
          AsyncData(:final value) => _MembersList(
            page: value,
            departments: departments,
            onEdit: (m) => showMemberDialog(context, member: m),
            onDelete: deleting ? null : _delete,
            onPage: (p) => setState(() => _page = p),
          ),
          AsyncError(:final error) => ErrorView.fromError(
            error,
            onRetry: () => ref.invalidate(pageProvider),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: LoadingView(message: 'Loading users…'),
          ),
        },
      ],
    );
  }
}

class _MembersList extends StatelessWidget {
  const _MembersList({
    required this.page,
    required this.departments,
    required this.onEdit,
    required this.onDelete,
    required this.onPage,
  });

  final PagedResponse<TeamMember> page;
  final List<Department> departments;
  final ValueChanged<TeamMember> onEdit;
  final ValueChanged<TeamMember>? onDelete;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final meta = page.meta;
    final names = {for (final d in departments) d.id: d.name};
    final compact = context.screenSize == ScreenSize.compact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShadCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, m) in page.data.indexed) ...[
                if (i > 0)
                  const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                _MemberRow(
                  member: m,
                  department: names[m.departmentId],
                  compact: compact,
                  onEdit: () => onEdit(m),
                  onDelete: onDelete == null ? null : () => onDelete!(m),
                ),
              ],
            ],
          ),
        ),
        Gap.md,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Showing ${meta.firstItem}–${meta.lastItem} of ${meta.total}',
              style: context.text.muted,
            ),
            _Pager(meta: meta, compact: compact, onPage: onPage),
          ],
        ),
      ],
    );
  }
}

/// Previous / "Page x of y" / Next. Icon-only buttons on phones.
class _Pager extends StatelessWidget {
  const _Pager({
    required this.meta,
    required this.compact,
    required this.onPage,
  });

  final PageMeta meta;
  final bool compact;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final previous = meta.hasPrevious ? () => onPage(meta.page - 1) : null;
    final next = meta.hasNext ? () => onPage(meta.page + 1) : null;
    const prevIcon = Icon(LucideIcons.chevronLeft, size: 16);
    const nextIcon = Icon(LucideIcons.chevronRight, size: 16);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          ShadIconButton.outline(
            icon: prevIcon,
            width: 32,
            height: 32,
            onPressed: previous,
          )
        else
          ShadButton.outline(
            size: ShadButtonSize.sm,
            leading: prevIcon,
            onPressed: previous,
            child: const Text('Previous'),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'Page ${meta.page} of ${meta.totalPages}',
            style: context.text.small,
          ),
        ),
        if (compact)
          ShadIconButton.outline(
            icon: nextIcon,
            width: 32,
            height: 32,
            onPressed: next,
          )
        else
          ShadButton.outline(
            size: ShadButtonSize.sm,
            trailing: nextIcon,
            onPressed: next,
            child: const Text('Next'),
          ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.department,
    required this.compact,
    required this.onEdit,
    required this.onDelete,
  });

  final TeamMember member;
  final String? department;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final badge = department == null
        ? Text('No department', style: context.text.muted)
        : ShadBadge.secondary(child: Text(department!));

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
              shape: BoxShape.circle,
            ),
            child: Text(member.initials, style: context.text.small),
          ),
          Gap.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: context.text.large,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  member.email,
                  style: context.text.muted,
                  overflow: TextOverflow.ellipsis,
                ),
                if (compact) ...[Gap.xs, badge],
              ],
            ),
          ),
          if (!compact) ...[
            SizedBox(
              width: 200,
              child: Align(alignment: Alignment.centerLeft, child: badge),
            ),
            Gap.md,
          ],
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
