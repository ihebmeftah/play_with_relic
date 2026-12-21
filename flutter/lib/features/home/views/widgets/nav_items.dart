import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A sidebar entry. [path] `null` = not built yet (shown with a "Soon"
/// badge). When a page ships, give it a route and set its path here.
class NavItem {
  const NavItem({required this.label, required this.icon, this.path});

  final String label;
  final IconData icon;
  final String? path;

  bool get available => path != null;
}

const mainNavItems = <NavItem>[
  NavItem(label: 'Dashboard', icon: LucideIcons.layoutDashboard, path: '/'),
  NavItem(label: 'My tasks', icon: LucideIcons.squareCheckBig),
  NavItem(label: 'Projects', icon: LucideIcons.folderKanban, path: '/projects'),
  NavItem(label: 'Calendar', icon: LucideIcons.calendarDays),
  NavItem(label: 'Inbox', icon: LucideIcons.inbox),
];

const workspaceNavItems = <NavItem>[
  NavItem(label: 'Team', icon: LucideIcons.users, path: '/team'),
  NavItem(label: 'Reports', icon: LucideIcons.chartColumn),
  NavItem(label: 'Settings', icon: LucideIcons.settings),
];
