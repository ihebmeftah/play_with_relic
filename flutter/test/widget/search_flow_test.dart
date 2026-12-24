import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/calendar/models/calendar.dart';
import 'package:taskflow/features/inbox/views/inbox_screen.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/projects/views/project_detail_screen.dart';
import 'package:taskflow/features/search/models/search_results.dart';
import 'package:taskflow/features/search/views/search_dialog.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

final results = SearchResults(
  tasks: [task(1, title: 'Apollo brief')],
  projects: const [
    ProjectSummary(id: 1, name: 'Apollo', status: ProjectStatus.active),
  ],
  people: [PersonHit(person: person(5, 'Apollonia'), canMessage: true)],
);

Future<void> shortcut(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await settle(tester);
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(const ValueKey('search-input')),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await settle(tester);
}

void main() {
  testWidgets('the bar searches once typing stops; a task opens', (
    tester,
  ) async {
    final search = FakeSearchRepository(results);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      search: search,
    );
    await tester.tap(find.text('Search tasks, projects, people…'));
    await settle(tester);
    await type(tester, ' apo ');
    expect(search.queries, ['apo']);
    await tester.tap(find.text('Apollo brief'));
    await settle(tester);
    expect(find.byType(SearchDialog), findsNothing);
    expect(find.text('Edit task'), findsOneWidget);
  });

  testWidgets('Ctrl+K opens it once; arrows and Enter pick a project', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      search: FakeSearchRepository(results),
      projects: FakeProjectsRepository(projects: [project(1, name: 'Apollo')]),
    );
    await shortcut(tester);
    await shortcut(tester);
    expect(find.byType(SearchDialog), findsOneWidget);
    await type(tester, 'apo');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  });

  testWidgets('a person opens their chat', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      search: FakeSearchRepository(results),
      inbox: FakeInboxRepository(contacts: [contact(5)]),
    );
    await shortcut(tester);
    await type(tester, 'apo');
    await tester.tap(find.text('Apollonia'));
    await settle(tester);
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('nothing found, on a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      size: const Size(390, 844),
    );
    await tester.tap(find.byKey(const ValueKey('open-search')));
    await settle(tester);
    await type(tester, 'zzz');
    expect(find.text('Nothing found for “zzz”.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
