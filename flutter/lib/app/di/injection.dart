import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../core/config/app_env.dart';
import '../../core/feedback/app_toaster.dart';
import '../../core/media/media.dart';
import '../../core/network/auth_events.dart';
import '../../core/network/dio_factory.dart';
import '../../core/network/token_refresher.dart';
import '../../core/storage/token_storage.dart';
import '../../features/attachments/data/attachment_picker.dart';
import '../../features/attachments/data/attachments_api.dart';
import '../../features/attachments/data/attachments_repository.dart';
import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/calendar/data/calendar_api.dart';
import '../../features/calendar/data/calendar_repository.dart';
import '../../features/health/data/health_api.dart';
import '../../features/health/data/health_repository.dart';
import '../../features/home/data/dashboard_api.dart';
import '../../features/home/data/dashboard_repository.dart';
import '../../features/inbox/data/inbox_api.dart';
import '../../features/inbox/data/inbox_repository.dart';
import '../../features/inbox/data/inbox_socket.dart';
import '../../features/projects/data/projects_api.dart';
import '../../features/projects/data/projects_repository.dart';
import '../../features/reports/data/reports_api.dart';
import '../../features/reports/data/reports_repository.dart';
import '../../features/search/data/search_api.dart';
import '../../features/search/data/search_repository.dart';
import '../../features/settings/data/image_file_picker.dart';
import '../../features/settings/data/settings_api.dart';
import '../../features/settings/data/settings_repository.dart';
import '../../features/tasks/data/tasks_api.dart';
import '../../features/tasks/data/tasks_repository.dart';
import '../../features/team/data/team_api.dart';
import '../../features/team/data/team_repository.dart';

/// Service locator for long-lived infrastructure (config, HTTP, storage,
/// APIs, repositories).
///
/// **get_it owns *how objects are built*; Riverpod owns *state*.** Riverpod
/// providers bridge to get_it (`ref => getIt<AuthRepository>()`), so tests
/// override the provider rather than touching get_it.
final getIt = GetIt.instance;

/// Root navigator key: lets [AppToaster] show toasts without a context.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// get_it name of the [Dio] for file transfers.
const _transfers = 'transfers';

/// Registers everything. Call once from `main` before `runApp`.
Future<void> configureDependencies({AppEnv? env}) async {
  final config = env ?? AppEnv.fromEnvironment();

  getIt
    // Core
    ..registerSingleton<AppEnv>(config)
    ..registerLazySingleton<Logger>(
      () => Logger(
        level: kReleaseMode ? Level.warning : Level.debug,
        printer: SimplePrinter(colors: false),
      ),
    )
    ..registerLazySingleton<AppToaster>(() => AppToaster(rootNavigatorKey))
    ..registerLazySingleton<AuthEventBus>(
      AuthEventBus.new,
      dispose: (bus) => bus.dispose(),
    )
    // Storage
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(
        webOptions: WebOptions(
          dbName: 'taskflow_secure',
          publicKey: 'taskflow_secure_key',
        ),
      ),
    )
    ..registerLazySingleton<TokenStorage>(
      () => TokenStorage(getIt<FlutterSecureStorage>()),
    )
    // Network
    ..registerLazySingleton<TokenRefresher>(
      () => TokenRefresher(
        createBareDio(env: getIt<AppEnv>(), logger: getIt<Logger>()),
        getIt<TokenStorage>(),
      ),
    )
    ..registerLazySingleton<Dio>(
      () => createDio(
        env: getIt<AppEnv>(),
        tokens: getIt<TokenStorage>(),
        events: getIt<AuthEventBus>(),
        refresher: getIt<TokenRefresher>(),
        logger: getIt<Logger>(),
      ),
    )
    // For files: long timeouts.
    ..registerLazySingleton<Dio>(
      () => createDio(
        env: getIt<AppEnv>(),
        tokens: getIt<TokenStorage>(),
        events: getIt<AuthEventBus>(),
        refresher: getIt<TokenRefresher>(),
        logger: getIt<Logger>(),
        transfers: true,
      ),
      instanceName: _transfers,
    )
    // APIs (Retrofit)
    ..registerLazySingleton<AttachmentsApi>(
      () => AttachmentsApi(getIt<Dio>(instanceName: _transfers)),
    )
    ..registerLazySingleton<ReportsApi>(
      () => ReportsApi(getIt<Dio>(instanceName: _transfers)),
    )
    ..registerLazySingleton<CalendarApi>(() => CalendarApi(getIt<Dio>()))
    ..registerLazySingleton<SearchApi>(() => SearchApi(getIt<Dio>()))
    ..registerLazySingleton<HealthApi>(() => HealthApi(getIt<Dio>()))
    ..registerLazySingleton<AuthApi>(() => AuthApi(getIt<Dio>()))
    ..registerLazySingleton<TeamApi>(() => TeamApi(getIt<Dio>()))
    ..registerLazySingleton<ProjectsApi>(() => ProjectsApi(getIt<Dio>()))
    ..registerLazySingleton<TasksApi>(() => TasksApi(getIt<Dio>()))
    ..registerLazySingleton<InboxApi>(() => InboxApi(getIt<Dio>()))
    ..registerLazySingleton<SettingsApi>(() => SettingsApi(getIt<Dio>()))
    ..registerLazySingleton<DashboardApi>(() => DashboardApi(getIt<Dio>()))
    // Repositories
    ..registerLazySingleton<AttachmentsRepository>(
      () => AttachmentsRepository(getIt<AttachmentsApi>()),
    )
    ..registerLazySingleton<ReportsRepository>(
      () => ReportsRepository(getIt<ReportsApi>()),
    )
    ..registerLazySingleton<CalendarRepository>(
      () => CalendarRepository(getIt<CalendarApi>()),
    )
    ..registerLazySingleton<SearchRepository>(
      () => SearchRepository(getIt<SearchApi>()),
    )
    ..registerLazySingleton<HealthRepository>(
      () => HealthRepository(getIt<HealthApi>()),
    )
    ..registerLazySingleton<TeamRepository>(
      () => TeamRepository(getIt<TeamApi>()),
    )
    ..registerLazySingleton<ProjectsRepository>(
      () => ProjectsRepository(getIt<ProjectsApi>()),
    )
    ..registerLazySingleton<TasksRepository>(
      () => TasksRepository(getIt<TasksApi>()),
    )
    ..registerLazySingleton<InboxRepository>(
      () => InboxRepository(getIt<InboxApi>()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepository(getIt<SettingsApi>()),
    )
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepository(getIt<DashboardApi>()),
    )
    ..registerLazySingleton<ImageFilePicker>(FilePickerImagePicker.new)
    ..registerLazySingleton<AttachmentPicker>(FilePickerAttachmentPicker.new)
    // Browser media
    ..registerLazySingleton<VoiceRecorder>(VoiceRecorder.platform)
    ..registerLazySingleton<ClipPlayer>(ClipPlayer.platform)
    ..registerLazySingleton<FileSaver>(FileSaver.platform)
    // Realtime
    ..registerLazySingleton<InboxSocket>(
      () => InboxSocket(
        apiBaseUrl: getIt<AppEnv>().apiBaseUrl,
        tokens: getIt<TokenStorage>(),
        refresher: getIt<TokenRefresher>(),
        logger: getIt<Logger>(),
      ),
      dispose: (s) => s.dispose(),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(
        getIt<AuthApi>(),
        getIt<TokenStorage>(),
        getIt<TokenRefresher>(),
      ),
    );
}
