import 'dart:io';

import 'package:relic/relic.dart';

import 'config/app_config.dart';
import 'controllers/attachment_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/department_controller.dart';
import 'controllers/inbox_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/session_controller.dart';
import 'controllers/project_controller.dart';
import 'controllers/dashboard_controller.dart';
import 'controllers/task_controller.dart';
import 'controllers/docs_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/meeting_controller.dart';
import 'controllers/overview_controller.dart';
import 'controllers/report_controller.dart';
import 'core/reports/report_renderer.dart';
import 'repositories/meeting_repository.dart';
import 'services/calendar_service.dart';
import 'services/meeting_service.dart';
import 'services/report_service.dart';
import 'services/search_service.dart';
import 'controllers/user_controller.dart';
import 'core/cache/rate_limiter.dart';
import 'core/geo/cached_geo_locator.dart';
import 'core/geo/ip_api_geo_locator.dart';
import 'core/redis/infrastructure.dart';
import 'core/security/password_hasher.dart';
import 'core/security/refresh_token_codec.dart';
import 'core/security/token_service.dart';
import 'core/storage/file_attachment_storage.dart';
import 'core/storage/file_avatar_storage.dart';
import 'database/connection.dart';
import 'entities/admin.dart';
import 'middleware/cors.dart';
import 'middleware/error_handler.dart';
import 'middleware/request_id.dart';
import 'middleware/request_logger.dart';
import 'core/exceptions/app_exception.dart';
import 'repositories/admin_repository.dart';
import 'repositories/attachment_repository.dart';
import 'repositories/cached/cached_account_repositories.dart';
import 'repositories/cached/cached_session_repository.dart';
import 'repositories/cached/versioned_work_repositories.dart';
import 'repositories/department_repository.dart';
import 'repositories/message_repository.dart';
import 'repositories/project_repository.dart';
import 'repositories/refresh_token_repository.dart';
import 'repositories/session_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/user_repository.dart';
import 'realtime/realtime_hub.dart';
import 'routes/api_routes.dart';
import 'services/attachment_service.dart';
import 'services/attachment_storage.dart';
import 'services/auth_service.dart';
import 'services/department_service.dart';
import 'services/avatar_storage.dart';
import 'services/geo_locator.dart';
import 'services/inbox_service.dart';
import 'services/presence_service.dart';
import 'services/profile_service.dart';
import 'services/project_service.dart';
import 'services/session_service.dart';
import 'services/dashboard_service.dart';
import 'services/task_service.dart';
import 'services/user_service.dart';
import 'services/workspace.dart';

/// Composition root: wires database → repositories → services → controllers
/// → routes, and wraps everything in global middleware.
///
/// Global middleware lives on an outer app that forwards `/**` to the router,
/// so it also runs for 404/405 responses (Relic skips `use` middleware for
/// unmatched routes).
///
/// [geoLocator] and [avatarStorage] default to ip-api.com (when
/// `GEOIP_LOOKUP` is on) and files under `UPLOADS_DIR/avatars`, and
/// [attachmentStorage] to files under `UPLOADS_DIR/attachments`; tests pass
/// their own.
///
/// [infra] is the shared store + message bus (Redis, see
/// [Infrastructure.connect]); default: in memory. It holds the auth
/// cache, rate-limit counters, dashboard cache, GeoIP cache and the
/// realtime fan-out between servers. Close it after the app.
RelicApp buildApp(
  AppConfig config, {
  required AppDatabase database,
  GeoLocator? geoLocator,
  AvatarStorage? avatarStorage,
  AttachmentStorage? attachmentStorage,
  Infrastructure? infra,
}) {
  final shared = infra ?? Infrastructure.inMemory();
  final store = shared.store;
  // Repositories. The cached ones drop their entries (and bump dashboard
  // versions) on every write; only the auth check reads accounts from the
  // cache (`withCachedReads`).
  final admins = CachedAdminRepository(OrmAdminRepository(database), store);
  final users = CachedUserRepository(OrmUserRepository(database), store);
  final departments = OrmDepartmentRepository(database);
  final projects = VersionedProjectRepository(
    OrmProjectRepository(database),
    store,
  );
  final tasks = VersionedTaskRepository(OrmTaskRepository(database), store);
  final attachments = AttachmentService(
    OrmAttachmentRepository(database),
    attachmentStorage ??
        FileAttachmentStorage(Directory('${config.uploadsDir}/attachments')),
  );
  final limiter = config.rateLimit ? RateLimiter(store) : null;
  final hasher = BcryptPasswordHasher(cost: config.auth.bcryptCost);
  final tokens = JwtTokenService(
    secret: config.auth.jwtSecret,
    ttl: config.auth.tokenTtl,
  );
  final refreshTokens = OrmRefreshTokenRepository(database);
  final sessions = CachedSessionRepository(
    OrmSessionRepository(database),
    store,
  );
  // Realtime: the hub is the publisher + presence registry of the
  // services; PresenceService decides who may connect and records
  // `lastSeenAt`.
  final realtimeHub = RealtimeHub(tokens, bus: shared.bus);
  shared.onClose(realtimeHub.close);
  realtimeHub.presence = PresenceService(
    Workspace(admins, users),
    users,
    publisher: realtimeHub,
  );

  final userService = UserService(
    users,
    admins,
    departments,
    hasher,
    attachments: attachments,
    refreshTokens: refreshTokens,
    publisher: realtimeHub,
    presence: realtimeHub,
  );
  final authService = AuthService(
    admins.withCachedReads(),
    users.withCachedReads(),
    hasher,
    tokens,
    refreshTokens: refreshTokens,
    sessions: sessions,
    refreshCodec: SecureRefreshTokenCodec(),
    refreshTtl: config.auth.refreshTtl,
    geo:
        geoLocator ??
        (config.geoIpLookup
            ? CachedGeoLocator(IpApiGeoLocator(), store)
            : const LocalOnlyGeoLocator()),
    publisher: realtimeHub,
    limiter: limiter,
  );
  // Sockets of a deactivated account or an ended session are closed too.
  realtimeHub.ensureActive = authService.ensureActive;
  final sessionService = SessionService(
    sessions,
    publisher: realtimeHub,
    presence: realtimeHub,
  );
  final profileController = ProfileController(
    ProfileService(
      admins,
      users,
      hasher,
      avatarStorage ??
          FileAvatarStorage(Directory('${config.uploadsDir}/avatars')),
      sessions: sessionService,
    ),
  );

  final workspace = Workspace(admins, users);
  final taskService = TaskService(tasks, projects, users, attachments);
  final meetingService = MeetingService(
    OrmMeetingRepository(database),
    workspace,
    projects,
  );

  final router = buildRouter(
    tokens: tokens,
    ensureActive: authService.ensureActive,
    healthController: HealthController(pingDatabase: database.ping),
    docsController: DocsController(),
    authController: AuthController(authService, trustProxy: config.trustProxy),
    profileController: profileController,
    sessionController: SessionController(sessionService),
    userController: UserController(userService),
    departmentController: DepartmentController(DepartmentService(departments)),
    projectController: ProjectController(
      ProjectService(projects, departments, users, attachments),
    ),
    taskController: TaskController(taskService),
    meetingController: MeetingController(meetingService),
    overviewController: OverviewController(
      CalendarService(projects, tasks, taskService, meetingService),
      SearchService(projects, tasks, taskService, meetingService, workspace),
    ),
    reportController: ReportController(
      ReportService(tasks, projects, users, departments, meetingService),
      ReportRenderer(),
    ),
    attachmentController: AttachmentController(attachments),
    dashboardController: DashboardController(
      DashboardService(tasks, projects, users, realtimeHub, attachments),
      cache: store,
    ),
    inboxController: InboxController(
      InboxService(
        OrmMessageRepository(database),
        admins,
        users,
        attachments,
        publisher: realtimeHub,
        presence: realtimeHub,
      ),
    ),
    realtimeHub: realtimeHub,
    limiter: limiter,
    trustProxy: config.trustProxy,
  );

  // Order: first `use` registered on the same path is outermost.
  final app = RelicApp();
  if (config.logRequests) app.use('/', requestLogger());
  app
    ..use('/', requestId())
    ..use('/', cors(origin: config.corsOrigin))
    ..use('/', errorHandler())
    ..any('/**', router.asHandler);
  return app;
}

/// Creates the first admin from `ADMIN_EMAIL` / `ADMIN_PASSWORD` when no
/// admin exists yet. Returns a short status line for the startup log.
Future<String> bootstrapAdmin(AppConfig config, AppDatabase database) async {
  final auth = config.auth;
  final (email, password) = (auth.adminEmail, auth.adminPassword);
  if (email == null || password == null) {
    final admins = await OrmAdminRepository(database).count();
    return admins > 0
        ? 'admin account present'
        : '⚠️  no admin yet: set ADMIN_EMAIL and ADMIN_PASSWORD in .env';
  }
  final service = AuthService(
    OrmAdminRepository(database),
    OrmUserRepository(database),
    BcryptPasswordHasher(cost: auth.bcryptCost),
    JwtTokenService(secret: auth.jwtSecret, ttl: auth.tokenTtl),
    refreshTokens: OrmRefreshTokenRepository(database),
    sessions: OrmSessionRepository(database),
    refreshCodec: SecureRefreshTokenCodec(),
    refreshTtl: auth.refreshTtl,
  );
  final Admin? admin;
  try {
    admin = await service.ensureAdmin(
      email: email,
      password: password,
      name: auth.adminName,
    );
  } on ConflictException {
    return '⚠️  no admin created: ADMIN_EMAIL $email belongs to a user';
  }
  return admin == null
      ? 'admin account present'
      : 'created admin ${admin.email}';
}
