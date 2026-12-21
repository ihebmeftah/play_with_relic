import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/projects/views/project_detail_screen.dart';
import 'package:taskflow/features/tasks/models/task.dart';
import 'package:taskflow/features/tasks/views/tasks_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;

Finder column(TaskStatus s) => find.byKey(ValueKey('board-column-${s.name}'));

Finder inColumn(TaskStatus s, String text) =>
    find.descendant(of: column(s), matching: find.text(text));

Future<void> go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
      .read(appRouterProvider)
      .go(location);
  await settle(tester);
}

/// Mouse drag of [card] onto the column [to].
Future<void> dragTo(WidgetTester tester, Finder card, TaskStatus to) async {
  final gesture = await tester.startGesture(
    tester.getCenter(card),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
  await gesture.moveBy(const Offset(20, 20));
  await tester.pump();
  await gesture.moveTo(tester.getCenter(column(to)));
  await tester.pump();
  await gesture.up();
  await settle(tester);
}

void main() {
  testWidgets('sidebar Tasks shows a board; drag moves a card', (tester) async {
    final tasks = FakeTasksRepository(
      tasks: [
        task(1, title: 'Write brief'),
        task(2, title: 'Review copy', status: TaskStatus.inReview),
        task(
          3,
          title: 'Logo',
          project: const TaskProject(id: 5, name: 'Apollo'),
        ),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      tasks: tasks,
    );
    await tester.tap(find.text('Tasks').first);
    await settle(tester);

    expect(find.byType(TasksScreen), findsOneWidget);
    for (final s in TaskStatus.columns) {
      expect(column(s), findsOneWidget);
    }
    expect(inColumn(TaskStatus.todo, 'Write brief'), findsOneWidget);
    expect(inColumn(TaskStatus.todo, 'Apollo'), findsOneWidget);
    expect(inColumn(TaskStatus.inReview, 'Review copy'), findsOneWidget);

    await dragTo(tester, find.text('Write brief'), TaskStatus.done);
    expect(tasks.moved, [(1, TaskStatus.done)]);
    expect(inColumn(TaskStatus.done, 'Write brief'), findsOneWidget);
    expect(inColumn(TaskStatus.todo, 'Write brief'), findsNothing);
  });

  testWidgets('a failed move puts the card back and toasts', (tester) async {
    final tasks = FakeTasksRepository(tasks: [task(1, title: 'Write brief')]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      tasks: tasks,
    );
    await go(tester, '/tasks');

    tasks.failNext = const ApiException(
      kind: ApiErrorKind.server,
      statusCode: 500,
      message: 'Boom',
    );
    await dragTo(tester, find.text('Write brief'), TaskStatus.inProgress);
    expect(inColumn(TaskStatus.todo, 'Write brief'), findsOneWidget);
    expect(find.text('Could not move task'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('new task without a project', (tester) async {
    final tasks = FakeTasksRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      tasks: tasks,
    );
    await go(tester, '/tasks');

    await tester.tap(find.text('New task'));
    await settle(tester);
    await tester.tap(find.text('Create task'));
    await settle(tester);
    expect(find.text('Enter a task title'), findsOneWidget);

    await enter(tester, 'Title', 'Buy domain');
    await tester.tap(find.text('Create task'));
    await settle(tester);

    final sent = tasks.created.single;
    expect(sent.title, 'Buy domain');
    expect(sent.status, TaskStatus.todo);
    expect(sent.projectId, isNull);
    expect(inColumn(TaskStatus.todo, 'Buy domain'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('tapping a card edits it; delete asks first', (tester) async {
    final tasks = FakeTasksRepository(tasks: [task(1, title: 'Write brief')]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      tasks: tasks,
    );
    await go(tester, '/tasks');

    await tester.tap(find.text('Write brief'));
    await settle(tester);
    expect(find.text('Edit task'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await settle(tester);
    expect(find.text('Delete Write brief?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await settle(tester);

    expect(tasks.deleted, [1]);
    expect(find.text('Write brief'), findsNothing);
    await drainToasts(tester);
  });

  testWidgets('project card opens its details and board', (tester) async {
    final projects = FakeProjectsRepository(
      projects: [project(5, name: 'Apollo')],
    );
    final tasks = FakeTasksRepository(
      tasks: [
        task(1, title: 'Solo task'),
        task(
          2,
          title: 'Apollo task',
          status: TaskStatus.inProgress,
          project: const TaskProject(id: 5, name: 'Apollo'),
        ),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: projects,
      tasks: tasks,
    );
    await go(tester, '/projects');
    await tester.tap(find.text('Apollo'));
    await settle(tester);

    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(inColumn(TaskStatus.inProgress, 'Apollo task'), findsOneWidget);
    expect(find.text('Solo task'), findsNothing);
    expect(tasks.filters.last.projectId, 5);

    // New tasks from here belong to the project.
    await tester.tap(find.text('New task'));
    await settle(tester);
    await enter(tester, 'Title', 'Launch');
    await tester.tap(find.text('Create task'));
    await settle(tester);
    expect(tasks.created.single.projectId, 5);
    await drainToasts(tester);
  });

  testWidgets('unknown project shows not found', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: testUser));
    await go(tester, '/projects/99');
    expect(find.text('Project not found'), findsOneWidget);
  });

  testWidgets('tasks board and project page fit a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      projects: FakeProjectsRepository(
        projects: [project(5, name: 'A project with a rather long name')],
      ),
      tasks: FakeTasksRepository(
        tasks: [
          task(
            1,
            title: 'A task with a fairly long title to wrap on phones',
            priority: TaskPriority.urgent,
            dueDate: DateTime(2020, 1, 1),
            project: const TaskProject(id: 5, name: 'A long project name'),
            assignee: const TaskAssignee(
              id: 2,
              name: 'Grace Hopper',
              email: 'g@x.io',
            ),
          ),
        ],
      ),
      size: const Size(390, 844),
    );
    await go(tester, '/tasks');
    expect(find.byType(TasksScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await go(tester, '/projects/5');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('New task'));
    await settle(tester);
    expect(find.text('Create task'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
