import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/home/views/home_screen.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/projects/views/projects_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;

Future<void> openProjects(WidgetTester tester) async {
  await tester.tap(find.text('Projects').first);
  await settle(tester);
}

void main() {
  testWidgets('sidebar Projects opens a paginated card grid', (tester) async {
    final projects = FakeProjectsRepository(
      projects: [
        project(
          1,
          name: 'Apollo',
          status: ProjectStatus.active,
          priority: ProjectPriority.urgent,
          department: const ProjectDepartment(id: 1, name: 'Engineering'),
          lead: const ProjectLead(id: 2, name: 'Grace', email: 'g@x.io'),
          dueDate: DateTime(2020, 1, 1),
        ),
        for (var i = 2; i <= 13; i++) project(i),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);

    expect(find.byType(ProjectsScreen), findsOneWidget);
    expect(find.text('Project 13'), findsOneWidget); // newest first
    expect(find.text('Apollo'), findsNothing);
    expect(find.text('Showing 1–12 of 13'), findsOneWidget);

    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Apollo'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('Urgent'), findsWidgets);
    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('Grace'), findsOneWidget);
    expect(find.text('Overdue · due Jan 1, 2020'), findsOneWidget);
  });

  testWidgets('empty list shows an empty state with a CTA', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: testUser));
    await openProjects(tester);
    expect(find.text('No projects yet'), findsOneWidget);
    expect(find.text('New project'), findsNWidgets(2));
  });

  testWidgets('search is debounced and filters the list', (tester) async {
    final projects = FakeProjectsRepository(
      projects: [
        project(1, name: 'Apollo'),
        project(2, name: 'Gemini'),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);

    await tester.enterText(
      find.descendant(
        of: find.byType(ShadInput),
        matching: find.byType(EditableText),
      ),
      'APOL',
    );
    await settle(tester);
    expect(projects.filters.last.search, 'APOL');
    expect(find.text('Apollo'), findsOneWidget);
    expect(find.text('Gemini'), findsNothing);

    await tester.enterText(
      find.descendant(
        of: find.byType(ShadInput),
        matching: find.byType(EditableText),
      ),
      'zzz',
    );
    await settle(tester);
    expect(find.text('No matching projects'), findsOneWidget);
  });

  testWidgets('load error shows retry, which recovers', (tester) async {
    final projects = FakeProjectsRepository(projects: [project(1)])
      ..listError = const ApiException(
        kind: ApiErrorKind.network,
        message: "Can't reach the server.",
      );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('New project'), findsOneWidget); // still usable

    projects.listError = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Project 1'), findsOneWidget);
  });

  testWidgets('new project: success closes the dialog and refreshes', (
    tester,
  ) async {
    final projects = FakeProjectsRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);

    await tester.tap(find.text('New project').first);
    await settle(tester);
    await enter(tester, 'Name', 'Apollo');
    await tester.tap(find.text('Create project'));
    await settle(tester);

    final sent = projects.created.single;
    expect(sent.name, 'Apollo');
    expect(sent.status, ProjectStatus.planning);
    expect(sent.priority, ProjectPriority.medium);
    expect(sent.departmentId, isNull);
    expect(find.text('Create project'), findsNothing);
    expect(find.text('Apollo'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('new project: blank name is caught; 422 shows inline', (
    tester,
  ) async {
    final projects = FakeProjectsRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);
    await tester.tap(find.text('New project').first);
    await settle(tester);

    await tester.tap(find.text('Create project'));
    await settle(tester);
    expect(find.text('Enter a project name'), findsOneWidget);
    expect(projects.created, isEmpty);

    projects.failNext = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 422,
      message: 'Validation failed',
      fieldErrors: {'leadId': 'User 9 not found'},
    );
    await enter(tester, 'Name', 'Apollo');
    await tester.tap(find.text('Create project'));
    await settle(tester);
    expect(find.text('User 9 not found'), findsOneWidget);
    expect(find.text('Create project'), findsOneWidget); // still open
    await drainToasts(tester);
  });

  testWidgets('edit keeps values and saves changes', (tester) async {
    final projects = FakeProjectsRepository(
      projects: [project(1, name: 'Apollo', priority: ProjectPriority.high)],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);

    await tester.tap(find.byIcon(LucideIcons.pencil).first);
    await settle(tester);
    expect(find.text('Edit project'), findsOneWidget);
    await enter(tester, 'Name', 'Apollo 2');
    await tester.tap(find.text('Save'));
    await settle(tester);

    final (id, sent) = projects.updated.single;
    expect(id, 1);
    expect(sent.name, 'Apollo 2');
    expect(sent.priority, ProjectPriority.high);
    expect(find.text('Apollo 2'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('delete asks first, then removes it', (tester) async {
    final projects = FakeProjectsRepository(
      projects: [project(1, name: 'Apollo')],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
    );
    await openProjects(tester);

    await tester.tap(find.byIcon(LucideIcons.trash2).first);
    await settle(tester);
    expect(find.text('Delete Apollo?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete'));
    await settle(tester);

    expect(projects.deleted, [1]);
    expect(find.text('No projects yet'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('members see their projects, write buttons per permission', (
    tester,
  ) async {
    final projects = FakeProjectsRepository(
      projects: [project(1, name: 'Apollo')],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: memberUser()),
      projects: projects,
    );
    await openProjects(tester);
    expect(find.byType(ProjectsScreen), findsOneWidget);
    expect(find.text('Apollo'), findsOneWidget);
    expect(
      find.text('Showing the projects you lead or work on.'),
      findsOneWidget,
    );
    expect(find.text('New project'), findsNothing);
    expect(find.byIcon(LucideIcons.pencil), findsNothing);
    expect(find.byIcon(LucideIcons.trash2), findsNothing);
  });

  testWidgets('projects.create + viewAll: New project, no hint', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(
        restored: memberUser(
          permissions: ['projects.viewAll', 'projects.create'],
        ),
      ),
      projects: FakeProjectsRepository(projects: [project(1, name: 'Apollo')]),
    );
    await openProjects(tester);
    expect(find.text('New project'), findsOneWidget);
    expect(
      find.text('Showing the projects you lead or work on.'),
      findsNothing,
    );
    expect(find.byIcon(LucideIcons.pencil), findsNothing);
  });

  testWidgets('projects page and dialog fit a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: FakeProjectsRepository(
        projects: [
          project(
            1,
            name: 'A project with a rather long name for a phone',
            status: ProjectStatus.onHold,
            priority: ProjectPriority.urgent,
            department: const ProjectDepartment(id: 1, name: 'Engineering'),
            startDate: DateTime(2026, 1, 10),
            dueDate: DateTime(2026, 12, 31),
          ),
        ],
      ),
      size: const Size(390, 844),
    );
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
        .read(appRouterProvider)
        .go('/projects');
    await settle(tester);
    expect(find.byType(ProjectsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(LucideIcons.pencil).first);
    await settle(tester);
    expect(find.text('Edit project'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
