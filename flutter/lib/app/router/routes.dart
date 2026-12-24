import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/register_screen.dart';
import '../../features/auth/views/splash_screen.dart';
import '../../features/calendar/views/calendar_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/home/views/widgets/app_shell.dart';
import '../../features/inbox/views/inbox_screen.dart';
import '../../features/projects/views/project_detail_screen.dart';
import '../../features/projects/views/projects_screen.dart';
import '../../features/reports/models/report.dart';
import '../../features/reports/views/reports_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/tasks/views/tasks_screen.dart';
import '../../features/team/views/team_screen.dart';

part 'routes.g.dart';

/// Typed routes (go_router_builder). Navigate with
/// `const HomeRoute().go(context)`, never with string paths.
/// After editing, run `make gen`.

// ---------------------------------------------------------------- public

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute({this.from});

  /// Where to continue once the session is restored.
  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const SplashScreen());
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute({this.from});

  /// Location to return to after signing in.
  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const LoginScreen());
}

@TypedGoRoute<RegisterRoute>(path: '/register')
class RegisterRoute extends GoRouteData with $RegisterRoute {
  const RegisterRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const RegisterScreen());
}

// ------------------------------------------------------- authenticated

/// Everything behind sign-in shares the sidebar/top-bar shell. Add new
/// pages (tasks, projects, ...) as children here.
@TypedShellRoute<AppShellRoute>(
  routes: <TypedRoute<RouteData>>[
    TypedGoRoute<HomeRoute>(path: '/'),
    TypedGoRoute<TasksRoute>(path: '/tasks'),
    TypedGoRoute<InboxRoute>(path: '/inbox'),
    TypedGoRoute<ProjectsRoute>(
      path: '/projects',
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProjectDetailRoute>(path: ':id'),
      ],
    ),
    TypedGoRoute<CalendarRoute>(path: '/calendar'),
    TypedGoRoute<TeamRoute>(path: '/team'),
    TypedGoRoute<ReportsRoute>(path: '/reports'),
    TypedGoRoute<SettingsRoute>(path: '/settings'),
  ],
)
class AppShellRoute extends ShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      AppShell(location: state.uri.path, child: navigator);
}

class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const HomeScreen());
}

/// Projects of the signed-in admin (admins only).
class ProjectsRoute extends GoRouteData with $ProjectsRoute {
  const ProjectsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const ProjectsScreen());
}

/// One project: details + its task board (`/projects/:id`).
class ProjectDetailRoute extends GoRouteData with $ProjectDetailRoute {
  const ProjectDetailRoute({required this.id});

  final int id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, ProjectDetailScreen(projectId: id));
}

/// Every task (with or without a project) on one board (admins only).
class TasksRoute extends GoRouteData with $TasksRoute {
  const TasksRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const TasksScreen());
}

/// Project dates, task due dates and meetings.
class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, const CalendarScreen());
}

/// Reports. [type] (`/reports?type=team`) is `tasks` by default.
class ReportsRoute extends GoRouteData with $ReportsRoute {
  const ReportsRoute({this.type});

  final String? type;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, ReportsScreen(type: ReportType.parse(type)));
}

/// Direct messages (admins and users). [contact] (`user:5`) is the open
/// conversation, kept in the URL (`/inbox?contact=user:5`).
class InboxRoute extends GoRouteData with $InboxRoute {
  const InboxRoute({this.contact});

  final String? contact;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, InboxScreen(contactKey: contact));
}

/// Team: users and departments (admins only). [tab] is `users` (default)
/// or `departments`, kept in the URL (`/team?tab=departments`).
class TeamRoute extends GoRouteData with $TeamRoute {
  const TeamRoute({this.tab});

  final String? tab;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, TeamScreen(tab: TeamTab.parse(tab)));
}

/// The signed-in account's settings (admins and users). [tab] is
/// `profile` (default), `password` or `sessions` (`/settings?tab=sessions`).
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute({this.tab});

  final String? tab;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(state, SettingsScreen(tab: SettingsTab.parse(tab)));
}

/// Short fade between pages: feels native on the web, no sliding.
CustomTransitionPage<void> fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
