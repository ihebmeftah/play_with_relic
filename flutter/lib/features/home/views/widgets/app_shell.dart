import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/widgets/theme_toggle.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../health/views/widgets/health_indicator.dart';
import '../../../inbox/controllers/inbox_controllers.dart';
import '../../../search/views/search_dialog.dart';
import 'sidebar.dart';
import 'user_menu.dart';

/// Authenticated layout: sidebar + top bar around the routed page.
/// Responsive: full sidebar ≥ 1200, icon rail ≥ 720, sheet below.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The realtime socket is for everyone, not just people with an inbox:
    // it is what makes this account show as online (and its last seen), and
    // brings account changes. Nothing else keeps it open without `inbox`.
    ref.listen(inboxConnectionProvider, (_, _) {});
    final size = context.screenSize;
    final body = Column(
      children: [
        _TopBar(location: location, showMenu: size == ScreenSize.compact),
        Expanded(child: child),
      ],
    );

    if (size == ScreenSize.compact) return SearchShortcut(child: body);
    return SearchShortcut(
      child: Row(
        children: [
          Sidebar(location: location, collapsed: size == ScreenSize.medium),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.location, required this.showMenu});

  final String location;
  final bool showMenu;

  void _openMenu(BuildContext context) {
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.left,
      builder: (sheetContext) => ShadSheet(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(maxWidth: 256),
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height,
          child: Sidebar(
            location: location,
            onNavigate: () => Navigator.of(sheetContext).pop(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final compact = context.screenSize == ScreenSize.compact;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.background.withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          if (showMenu) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.menu, size: 20),
                  onPressed: () => _openMenu(context),
                ),
                // Unread messages: the sidebar (and its badge) is hidden.
                if ((ref.watch(inboxUnreadProvider).value ?? 0) > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: IgnorePointer(
                      child: Container(
                        key: const ValueKey('menu-unread-dot'),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Gap.sm,
            const AppLogo(size: 26, showName: false),
            const Spacer(),
            ShadIconButton.ghost(
              key: const ValueKey('open-search'),
              icon: const Icon(
                LucideIcons.search,
                size: 18,
                semanticLabel: 'Search',
              ),
              onPressed: () => openSearch(context, ref),
            ),
          ] else
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _SearchButton(onTap: () => openSearch(context, ref)),
                ),
              ),
            ),
          Gap.md,
          HealthIndicator(compact: compact),
          const ThemeToggle(),
          Gap.sm,
          const UserMenu(),
        ],
      ),
    );
  }
}

/// Looks like a search input; opens the search dialog.
class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShadButton.outline(
      onPressed: onTap,
      width: double.infinity,
      height: 38,
      mainAxisAlignment: MainAxisAlignment.start,
      foregroundColor: colors.mutedForeground,
      hoverForegroundColor: colors.foreground,
      expands: true,
      leading: const Icon(LucideIcons.search, size: 16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Search tasks, projects, people…',
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: colors.border),
            ),
            child: Text('⌘K', style: context.text.muted.copyWith(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
