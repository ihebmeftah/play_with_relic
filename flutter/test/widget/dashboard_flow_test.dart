import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/home/models/dashboard.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/projects/views/project_detail_screen.dart';
import 'package:taskflow/features/tasks/models/task.dart';
import 'package:taskflow/features/tasks/views/widgets/task_form_dialog.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  final today = DateTime.now();
  final full = dashboard(
    byStatus: {'todo': 4, 'inProgress': 2, 'inReview': 1, 'done': 3},
    overdue: 2,
    dueToday: 1,
    completedThisWeek: 3,
    focus: [
      task(
        7,
        title: 'Fix login bug',
        priority: TaskPriority.urgent,
        dueDate: DateTime(today.year, today.month, today.day - 2),
        project: const TaskProject(id: 2, name: 'Web app'),
      ),
      task(8, title: 'Write release notes', priority: TaskPriority.high),
    ],
    projects: const [
      DashboardProject(
        id: 2,
        name: 'Web app',
        status: ProjectStatus.active,
        priority: ProjectPriority.high,
        taskCount: 4,
        doneCount: 1,
      ),
    ],
    team: const DashboardTeam(members: 5, active: 4, online: 2),
  );

  testWidgets('admin: live counters, focus, projects, team', (tester) async {
    final repo = FakeDashboardRepository(value: full);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      dashboard: repo,
    );

    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('10'), findsOneWidget); // total
    expect(find.text('+ 1 in review'), findsOneWidget);
    expect(find.text('1 due today'), findsOneWidget);
    expect(find.text('Fix login bug'), findsOneWidget);
    expect(find.textContaining('Overdue ·'), findsOneWidget);
    expect(find.text('Write release notes'), findsOneWidget);
    expect(find.text('1/4 tasks done'), findsOneWidget);
    expect(find.text('Online now'), findsOneWidget);
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('New project'), findsOneWidget);

    // A focus task opens its dialog; closing it reloads the overview.
    final loads = repo.loads;
    await tester.tap(find.text('Fix login bug'));
    await settle(tester);
    expect(find.byType(TaskFormDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(repo.loads, greaterThan(loads));

    // A project row opens the project.
    await tester.tap(find.text('1/4 tasks done'));
    await settle(tester);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  });

  testWidgets('member without permissions: own scope, read only', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: memberUser()),
      dashboard: FakeDashboardRepository(
        value: dashboard(
          allTasks: false,
          byStatus: {'todo': 1},
          focus: [task(9, title: 'Mine', priority: TaskPriority.high)],
        ),
      ),
    );

    expect(find.text('My tasks'), findsOneWidget);
    expect(find.text('Showing the tasks assigned to you.'), findsOneWidget);
    expect(find.text('New task'), findsNothing);
    expect(find.text('New project'), findsNothing);
    expect(find.text('Online now'), findsNothing);
    await tester.tap(find.text('Mine'));
    await settle(tester);
    expect(find.byType(TaskFormDialog), findsNothing);
  });

  testWidgets('load error shows retry, which recovers', (tester) async {
    final repo = FakeDashboardRepository(value: full)
      ..error = const ApiException(
        kind: ApiErrorKind.server,
        message: 'Boom',
        statusCode: 500,
      );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      dashboard: repo,
    );
    expect(find.text('Boom'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Fix login bug'), findsOneWidget);
  });

  testWidgets('refreshes every minute while open', (tester) async {
    final repo = FakeDashboardRepository(value: full);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      dashboard: repo,
    );
    final loads = repo.loads;
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(repo.loads, loads + 1);
  });

  testWidgets('dashboard fits a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      dashboard: FakeDashboardRepository(value: full),
      size: const Size(390, 844),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Fix login bug'), findsOneWidget);
  });
}
