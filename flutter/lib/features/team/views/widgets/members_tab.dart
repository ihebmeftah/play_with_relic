import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/network/paged_response.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/pager.dart';
import '../../../../core/widgets/presence.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/permission.dart';
import '../../../auth/models/user.dart';
import '../../../inbox/controllers/inbox_controllers.dart';
import '../../../inbox/models/inbox.dart';
import '../../../inbox/views/widgets/contact_avatar.dart';
import '../../controllers/team_controllers.dart';
import '../../models/department.dart';
import '../../models/team_member.dart';
import '../../models/team_requests.dart';
import 'confirm_delete.dart';
import 'member_form_dialog.dart';

/// Users tab: department filter, paginated list, add/edit/delete (each
/// action shown only with its `users.*` permission; a member never acts on
/// their own row here, that's Settings).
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

  /// Deactivating asks first: it logs the user out of every open app.
  Future<void> _toggleActive(TeamMember member) async {
    final activate = !member.isActive;
    if (!activate) {
      final ok = await confirmDelete(
        context,
        title: 'Deactivate ${member.name}?',
        message:
            'They are signed out right away, everywhere, and can\'t sign in '
            'until you activate them again. Their data is kept.',
        confirmLabel: 'Deactivate',
      );
      if (!ok || !mounted) return;
    }
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(memberStatusControllerProvider.notifier)
        .setActive(member.id, active: activate);
    if (error != null) {
      toaster.apiError(error);
    } else {
      toaster.success(
        activate ? '${member.name} activated' : '${member.name} deactivated',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the (auto-dispose) controllers live through their calls.
    final deleting = ref.watch(teamDeleteControllerProvider).isLoading;
    final toggling = ref.watch(memberStatusControllerProvider).isLoading;
    final live = ref.watch(inboxPresenceProvider);
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final pageProvider = membersProvider(
      page: _page,
      departmentId: _departmentId,
    );
    final members = ref.watch(pageProvider);
    final me = ref.watch(sessionControllerProvider).value;
    final canCreate = me?.can(Permission.usersCreate) ?? false;
    final canUpdate = me?.can(Permission.usersUpdate) ?? false;
    final canDelete = me?.can(Permission.usersDelete) ?? false;
    // Members can't manage their own account from here (the API says 403).
    bool mine(TeamMember m) =>
        me != null && me.role == UserRole.user && me.id == m.id;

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
        if (canCreate)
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
            message: canCreate
                ? 'Add users so they can sign in to your workspace.'
                : 'Nobody to show here yet.',
            action: canCreate
                ? ShadButton(
                    leading: const Icon(LucideIcons.userPlus, size: 16),
                    onPressed: () => showMemberDialog(context),
                    child: const Text('Add user'),
                  )
                : null,
          ),
          AsyncData(:final value) => _MembersList(
            page: value,
            departments: departments,
            presence: (m) => presenceOf(
              live,
              AccountRef(role: UserRole.user, id: m.id),
              online: m.online,
              lastSeenAt: m.lastSeenAt,
            ),
            showPermissions: me?.isAdmin ?? false,
            canEdit: (m) => canUpdate && !mine(m),
            canDelete: (m) => canDelete && !mine(m),
            onEdit: (m) => showMemberDialog(context, member: m),
            onToggleActive: toggling ? null : _toggleActive,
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
    required this.presence,
    required this.showPermissions,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
    required this.onPage,
  });

  final PagedResponse<TeamMember> page;
  final List<Department> departments;
  final Presence Function(TeamMember) presence;
  final bool showPermissions;
  final bool Function(TeamMember) canEdit;
  final bool Function(TeamMember) canDelete;
  final ValueChanged<TeamMember> onEdit;
  final ValueChanged<TeamMember>? onToggleActive;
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
                  presence: presence(m),
                  showPermissions: showPermissions,
                  onEdit: canEdit(m) ? () => onEdit(m) : null,
                  showEdit: canEdit(m),
                  showDelete: canDelete(m),
                  onToggleActive: onToggleActive == null
                      ? null
                      : () => onToggleActive!(m),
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
            Pager(meta: meta, compact: compact, onPage: onPage),
          ],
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
    required this.presence,
    required this.showPermissions,
    required this.showEdit,
    required this.showDelete,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
  });

  final TeamMember member;
  final String? department;
  final bool compact;
  final Presence presence;
  final bool showPermissions;
  final bool showEdit;
  final bool showDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final badge = department == null
        ? Text('No department', style: context.text.muted)
        : ShadBadge.secondary(child: Text(department!));
    final active = member.isActive;
    final online = active && presence.online;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          ContactAvatar(
            key: ValueKey('member-avatar-${member.id}'),
            initials: member.initials,
            avatarUrl: member.avatarUrl,
            online: online,
          ),
          Gap.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name,
                        style: context.text.large.copyWith(
                          color: active ? null : context.colors.mutedForeground,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!active) ...[
                      Gap.sm,
                      const ShadBadge.destructive(child: Text('Deactivated')),
                    ],
                    if (showPermissions && !compact) ...[
                      Gap.sm,
                      _PermissionsBadge(member: member),
                    ],
                  ],
                ),
                Text(
                  member.email,
                  style: context.text.muted,
                  overflow: TextOverflow.ellipsis,
                ),
                if (active)
                  PresenceText(
                    key: ValueKey('presence-${member.id}'),
                    online: online,
                    lastSeenAt: presence.lastSeenAt,
                  ),
                if (compact) ...[
                  Gap.xs,
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      badge,
                      if (showPermissions) _PermissionsBadge(member: member),
                    ],
                  ),
                ],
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
          if (showEdit) ...[
            ShadTooltip(
              builder: (_) => const Text('Edit'),
              child: ShadIconButton.ghost(
                key: ValueKey('edit-member-${member.id}'),
                icon: const Icon(LucideIcons.pencil, size: 16),
                onPressed: onEdit,
              ),
            ),
            ShadTooltip(
              builder: (_) => Text(active ? 'Deactivate' : 'Activate'),
              child: ShadIconButton.ghost(
                key: ValueKey('toggle-active-${member.id}'),
                icon: Icon(
                  active ? LucideIcons.userX : LucideIcons.userCheck,
                  size: 16,
                ),
                onPressed: onToggleActive,
              ),
            ),
          ],
          if (showDelete)
            ShadTooltip(
              builder: (_) => const Text('Delete'),
              child: ShadIconButton.ghost(
                key: ValueKey('delete-member-${member.id}'),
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

/// "3 permissions", with the list in a tooltip (admin view).
class _PermissionsBadge extends StatelessWidget {
  const _PermissionsBadge({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final grants = member.grants;
    final n = grants.length;
    return ShadTooltip(
      builder: (_) => Text(
        n == 0
            ? 'No permissions'
            : [
                for (final g in PermissionGroup.values)
                  for (final p in g.permissions)
                    if (grants.contains(p)) '${g.title}: ${p.label}',
              ].join('\n'),
      ),
      child: ShadBadge.outline(
        key: ValueKey('permissions-${member.id}'),
        child: Text(n == 1 ? '1 permission' : '$n permissions'),
      ),
    );
  }
}
