import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../inbox/controllers/inbox_controllers.dart';
import '../../../inbox/views/widgets/contact_avatar.dart';
import 'nav_items.dart';

/// App navigation. [collapsed] shows icons only (medium screens). Pages
/// the signed-in account can't open (permissions) are left out.
class Sidebar extends ConsumerWidget {
  const Sidebar({
    super.key,
    required this.location,
    this.collapsed = false,
    this.onNavigate,
  });

  final String location;
  final bool collapsed;

  /// Called after a tap (used to close the mobile sheet).
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    List<NavItem> visible(List<NavItem> items) => [
      for (final i in items)
        if (i.visibleTo(user)) i,
    ];
    return Container(
      width: collapsed ? 72 : 256,
      decoration: BoxDecoration(
        color: context.colors.card,
        border: Border(right: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 64,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 0 : AppSpacing.lg,
              ),
              child: Align(
                alignment: collapsed ? Alignment.center : Alignment.centerLeft,
                child: AppLogo(size: 30, showName: !collapsed),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              children: [
                _Section(
                  title: 'Menu',
                  items: visible(mainNavItems),
                  location: location,
                  collapsed: collapsed,
                  onNavigate: onNavigate,
                ),
                Gap.xl,
                _Section(
                  title: 'Workspace',
                  items: visible(workspaceNavItems),
                  location: location,
                  collapsed: collapsed,
                  onNavigate: onNavigate,
                ),
              ],
            ),
          ),
          if (!collapsed) const _ProTipCard(),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.items,
    required this.location,
    required this.collapsed,
    required this.onNavigate,
  });

  final String title;
  final List<NavItem> items;
  final String location;
  final bool collapsed;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!collapsed)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              0,
              AppSpacing.sm,
            ),
            child: Text(
              title.toUpperCase(),
              style: context.text.muted.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: _NavTile(
              item: item,
              selected: item.matches(location),
              collapsed: collapsed,
              onTap: item.available
                  ? () {
                      context.go(item.path!);
                      onNavigate?.call();
                    }
                  : null,
            ),
          ),
      ],
    );
  }
}

class _NavTile extends ConsumerWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final bool collapsed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final count = switch (item.badge) {
      NavBadge.inboxUnread => ref.watch(inboxUnreadProvider).value ?? 0,
      null => 0,
    };
    final fg = selected
        ? colors.primary
        : item.available
        ? colors.foreground
        : colors.mutedForeground;

    final tile = ShadButton.ghost(
      onPressed: onTap,
      width: double.infinity,
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : AppSpacing.md),
      mainAxisAlignment: collapsed
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      backgroundColor: selected ? colors.primary.withValues(alpha: 0.1) : null,
      hoverBackgroundColor: selected
          ? colors.primary.withValues(alpha: 0.14)
          : colors.accent,
      foregroundColor: fg,
      hoverForegroundColor: selected ? colors.primary : colors.foreground,
      expands: !collapsed,
      leading: collapsed && count > 0
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(item.icon, size: 18),
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    key: const ValueKey('nav-badge-dot'),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            )
          : Icon(item.icon, size: 18),
      child: collapsed
          ? null
          : Row(
              children: [
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (count > 0)
                  CountBadge(
                    key: ValueKey('nav-badge-${item.label}'),
                    count: count,
                  ),
                if (!item.available)
                  ShadBadge.secondary(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 0,
                    ),
                    child: Text(
                      'Soon',
                      style: context.text.small.copyWith(fontSize: 10),
                    ),
                  ),
              ],
            ),
    );

    if (!collapsed && item.available) return tile;
    return ShadTooltip(
      builder: (_) => Text(
        !item.available
            ? '${item.label} · coming soon'
            : count > 0
            ? '${item.label} · $count unread'
            : item.label,
      ),
      child: tile,
    );
  }
}

class _ProTipCard extends StatelessWidget {
  const _ProTipCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.sparkles, size: 18, color: colors.primary),
          Gap.sm,
          Text(
            'Tasks are coming next',
            style: context.text.small.copyWith(fontWeight: FontWeight.w600),
          ),
          Gap.xs,
          Text(
            'Boards, priorities and due dates land in the next release.',
            style: context.text.muted.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
