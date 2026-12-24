import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/app/di/core_providers.dart';
import 'package:taskflow/app/di/injection.dart';
import 'package:taskflow/core/config/app_env.dart';
import 'package:taskflow/core/feedback/app_toaster.dart';
import 'package:taskflow/core/network/auth_events.dart';
import 'package:taskflow/features/attachments/controllers/attachments_controllers.dart';
import 'package:taskflow/features/auth/controllers/session_controller.dart';
import 'package:taskflow/features/calendar/controllers/calendar_controllers.dart';
import 'package:taskflow/features/health/controllers/health_controller.dart';
import 'package:taskflow/features/home/controllers/dashboard_controllers.dart';
import 'package:taskflow/features/inbox/controllers/inbox_controllers.dart';
import 'package:taskflow/features/projects/controllers/projects_controllers.dart';
import 'package:taskflow/features/reports/controllers/reports_controllers.dart';
import 'package:taskflow/features/search/controllers/search_controllers.dart';
import 'package:taskflow/features/settings/controllers/settings_controllers.dart';
import 'package:taskflow/features/tasks/controllers/tasks_controllers.dart';
import 'package:taskflow/features/team/controllers/team_controllers.dart';

import 'fakes.dart';

const testEnv = AppEnv(
  appName: 'Taskflow',
  environment: AppEnvironment.development,
  apiBaseUrl: 'http://localhost:8080',
  connectTimeout: Duration(seconds: 1),
  receiveTimeout: Duration(seconds: 1),
  enableHttpLogs: false,
);

/// Pumps the real [App] (router, guards, screens) on a desktop-sized
/// viewport, with fake repositories instead of HTTP.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeHealthRepository? health,
  FakeTeamRepository? team,
  FakeProjectsRepository? projects,
  FakeTasksRepository? tasks,
  FakeInboxRepository? inbox,
  FakeInboxSocket? socket,
  FakeSettingsRepository? settings,
  FakeImagePicker? picker,
  FakeDashboardRepository? dashboard,
  FakeAttachmentsRepository? attachments,
  FakeAttachmentPicker? files,
  FakeVoiceRecorder? recorder,
  FakeClipPlayer? player,
  FakeFileSaver? saver,
  FakeCalendarRepository? calendar,
  FakeSearchRepository? search,
  FakeReportsRepository? reports,
  Size size = const Size(1440, 900),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final events = AuthEventBus();
  addTearDown(events.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appEnvProvider.overrideWithValue(testEnv),
        toasterProvider.overrideWithValue(AppToaster(rootNavigatorKey)),
        authEventBusProvider.overrideWithValue(events),
        authRepositoryProvider.overrideWithValue(auth),
        healthRepositoryProvider.overrideWithValue(
          health ?? FakeHealthRepository(),
        ),
        teamRepositoryProvider.overrideWithValue(team ?? FakeTeamRepository()),
        projectsRepositoryProvider.overrideWithValue(
          projects ?? FakeProjectsRepository(),
        ),
        tasksRepositoryProvider.overrideWithValue(
          tasks ?? FakeTasksRepository(),
        ),
        inboxRepositoryProvider.overrideWithValue(
          inbox ?? FakeInboxRepository(),
        ),
        inboxSocketProvider.overrideWithValue(socket ?? FakeInboxSocket()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
        imageFilePickerProvider.overrideWithValue(picker ?? FakeImagePicker()),
        attachmentsRepositoryProvider.overrideWithValue(
          attachments ?? FakeAttachmentsRepository(),
        ),
        attachmentPickerProvider.overrideWithValue(
          files ?? FakeAttachmentPicker(),
        ),
        voiceRecorderProvider.overrideWithValue(
          recorder ?? FakeVoiceRecorder(),
        ),
        clipPlayerProvider.overrideWithValue(player ?? FakeClipPlayer()),
        fileSaverProvider.overrideWithValue(saver ?? FakeFileSaver()),
        calendarRepositoryProvider.overrideWithValue(
          calendar ?? FakeCalendarRepository(),
        ),
        searchRepositoryProvider.overrideWithValue(
          search ?? FakeSearchRepository(),
        ),
        reportsRepositoryProvider.overrideWithValue(
          reports ?? FakeReportsRepository(),
        ),
        dashboardRepositoryProvider.overrideWithValue(
          dashboard ?? FakeDashboardRepository(),
        ),
      ],
      child: const App(),
    ),
  );
  await settle(tester);
}

/// Advances time without `pumpAndSettle` (repeating animations, e.g. the
/// splash pulse, would never settle).
Future<void> settle(WidgetTester tester, [int frames = 20]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Lets toast timers expire so no timer is pending when the test ends.
Future<void> drainToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await settle(tester);
}
