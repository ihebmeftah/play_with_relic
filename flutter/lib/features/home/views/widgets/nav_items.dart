import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../auth/models/user.dart';

/// A sidebar entry. [path] `null` = not built yet (shown with a "Soon"
/// badge). When a page ships, give it a route and set its path here.
/// A live counter shown next to a [NavItem].
enum NavBadge {
  /// Unread inbox messages.
  inboxUnread,
}

class NavItem {
  const NavItem({
    required this.label,
    required this.icon,
    this.path,
    this.badge,
  });

  final String label;
  final IconData icon;
  final String? path;
  final NavBadge? badge;

  bool get available => path != null;

  /// Whether [user] gets this entry: pages their permissions don't open
  /// (`User.canOpen`) are left out of the menu.
  bool visibleTo(User? user) =>
      path == null || user == null || user.canOpen(path!);

  /// Whether [location] is this page or one of its sub-pages
  /// (`/projects/7` selects Projects).
  bool matches(String location) =>
      path != null &&
      (location == path || (path != '/' && location.startsWith('$path/')));
}

const mainNavItems = <NavItem>[
  NavItem(label: 'Dashboard', icon: LucideIcons.layoutDashboard, path: '/'),
  NavItem(label: 'Tasks', icon: LucideIcons.squareCheckBig, path: '/tasks'),
  NavItem(label: 'Projects', icon: LucideIcons.folderKanban, path: '/projects'),
  NavItem(label: 'Calendar', icon: LucideIcons.calendarDays),
  NavItem(
    label: 'Inbox',
    icon: LucideIcons.inbox,
    path: '/inbox',
    badge: NavBadge.inboxUnread,
  ),
];

const workspaceNavItems = <NavItem>[
  NavItem(label: 'Team', icon: LucideIcons.users, path: '/team'),
  NavItem(label: 'Reports', icon: LucideIcons.chartColumn),
  NavItem(label: 'Settings', icon: LucideIcons.settings, path: '/settings'),
];
