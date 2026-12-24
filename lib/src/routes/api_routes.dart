import 'package:relic/relic.dart';

import '../controllers/attachment_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/session_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/department_controller.dart';
import '../controllers/inbox_controller.dart';
import '../controllers/meeting_controller.dart';
import '../controllers/overview_controller.dart';
import '../controllers/report_controller.dart';
import '../controllers/project_controller.dart';
import '../controllers/task_controller.dart';
import '../controllers/docs_controller.dart';
import '../controllers/health_controller.dart';
import '../controllers/user_controller.dart';
import '../core/cache/rate_limiter.dart';
import '../core/http/json_response.dart';
import '../core/security/token_service.dart';
import '../entities/account.dart';
import '../entities/role.dart';
import '../middleware/authenticate.dart';
import '../middleware/rate_limit.dart';
import '../middleware/require_permission.dart';
import '../middleware/require_role.dart';
import '../entities/permission.dart';
import '../realtime/realtime_hub.dart';
import 'attachment_routes.dart';
import 'auth_routes.dart';
import 'avatar_routes.dart';
import 'dashboard_routes.dart';
import 'department_routes.dart';
import 'project_routes.dart';
import 'task_routes.dart';
import 'docs_routes.dart';
import 'health_routes.dart';
import 'inbox_routes.dart';
import 'meeting_routes.dart';
import 'overview_routes.dart';
import 'user_routes.dart';

/// Builds the application router: every route and route-scoped middleware.
///
/// To add a resource: create its controller + `XxxRoutes` and inject it
/// into the `/api/v1` group below.
RelicRouter buildRouter({
  required TokenService tokens,
  Future<Account> Function(AuthClaims claims)? ensureActive,
  required HealthController healthController,
  required DocsController docsController,
  required AuthController authController,
  required ProfileController profileController,
  required SessionController sessionController,
  required UserController userController,
  required DepartmentController departmentController,
  required ProjectController projectController,
  required TaskController taskController,
  required DashboardController dashboardController,
  required AttachmentController attachmentController,
  required InboxController inboxController,
  required MeetingController meetingController,
  required OverviewController overviewController,
  required ReportController reportController,
  required RealtimeHub realtimeHub,
  RateLimiter? limiter,
  bool trustProxy = false,
}) {
  // Reusable access rules.
  // 401 without a valid token, or for an account deleted/deactivated since.
  final authenticated = authenticate(tokens, ensureActive: ensureActive);
  final adminOnly = requireRole(Role.admin); // 403 unless admin
  // Admins pass every permission check; users need the listed ones.
  const write = {Method.put, Method.patch};
  // Reading users/departments: user managers, and whoever fills in a
  // project lead or a task assignee.
  const pickPeople = {
    Permission.usersView,
    Permission.usersCreate,
    Permission.usersUpdate,
    Permission.usersDelete,
    Permission.projectsCreate,
    Permission.projectsUpdate,
    Permission.tasksCreate,
    Permission.tasksUpdate,
  };
  Middleware crud(
    Set<Permission> read,
    Permission create,
    Permission update,
    Permission delete,
  ) => requirePermissions({
    if (read.isNotEmpty) Method.get: read,
    Method.post: {create},
    for (final m in write) m: {update},
    Method.delete: {delete},
  });

  // Health and API docs are public (outside /api/v1).
  final router = RelicRouter()
    ..inject(HealthRoutes(healthController))
    ..inject(DocsRoutes(docsController));

  router.group('/api/v1')
    ..inject(
      AuthRoutes(
        authController,
        profileController,
        sessionController,
        authenticated: authenticated,
        adminOnly: adminOnly,
        limit: limiter == null
            ? null
            : (name, rule) => rateLimit(
                limiter,
                name: name,
                rule: rule,
                trustProxy: trustProxy,
              ),
      ),
    )
    // Public: profile photos (random, unguessable names).
    ..inject(AvatarRoutes(profileController))
    // The admin, or users with `users.*` permissions, manage the
    // workspace's users.
    ..inject(
      UserRoutes(
        userController,
        middleware: [
          authenticated,
          crud(
            pickPeople,
            Permission.usersCreate,
            Permission.usersUpdate,
            Permission.usersDelete,
          ),
        ],
      ),
    )
    // Departments: written by the admin only, read by people pickers.
    ..inject(
      DepartmentRoutes(
        departmentController,
        middleware: [
          authenticated,
          requireRole(Role.admin, only: writeMethods),
          requirePermissions({Method.get: pickPeople}),
        ],
      ),
    )
    // Everyone sees their own projects (all with `projects.viewAll`);
    // changes need `projects.*`.
    ..inject(
      ProjectRoutes(
        projectController,
        middleware: [
          authenticated,
          crud(
            const {},
            Permission.projectsCreate,
            Permission.projectsUpdate,
            Permission.projectsDelete,
          ),
        ],
      ),
    )
    // Same for tasks (own = assigned to them; all with `tasks.viewAll`).
    ..inject(
      TaskRoutes(
        taskController,
        middleware: [
          authenticated,
          crud(
            const {},
            Permission.tasksCreate,
            Permission.tasksUpdate,
            Permission.tasksDelete,
          ),
        ],
      ),
    )
    // Any signed-in account uploads; attaching the file needs the right to
    // write the project / task / message it goes on.
    ..inject(
      AttachmentRoutes(attachmentController, authenticated: authenticated),
    )
    // Any signed-in account: an overview of what they can see.
    ..inject(DashboardRoutes(dashboardController, authenticated: authenticated))
    // Meetings one organises or is invited to; scheduling needs
    // `meetings.create`.
    ..inject(
      MeetingRoutes(
        meetingController,
        authenticated: authenticated,
        canSchedule: requirePermission(Permission.meetingsCreate),
      ),
    )
    // Any signed-in account: calendar, search and reports over what they
    // can see.
    ..inject(
      OverviewRoutes(
        overviewController,
        reportController,
        authenticated: authenticated,
      ),
    )
    // Any signed-in account: direct messages inside the workspace, plus
    // the realtime socket (authenticated by its first frame).
    ..inject(
      InboxRoutes(
        inboxController,
        realtimeHub,
        // Inbox REST needs the `inbox` permission; the socket stays open to
        // everyone (presence, sessions, account events).
        authenticated: (h) =>
            authenticated(requirePermission(Permission.inbox)(h)),
      ),
    );

  router.fallback = respondWith(
    (req) => JsonResponse.error(404, 'Route ${req.url.path} not found'),
  );
  return router;
}
