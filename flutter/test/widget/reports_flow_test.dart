import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/projects/models/project_requests.dart'
    show formatApiDate;
import 'package:taskflow/features/reports/models/report.dart';
import 'package:taskflow/features/reports/views/reports_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'tasks_flow_test.dart' show go;

Future<void> choose(WidgetTester tester, String key, String option) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await settle(tester);
  await tester.tap(find.text(option).last);
  await settle(tester);
}

void main() {
  testWidgets('preview, filters and the three downloads', (tester) async {
    final reports = FakeReportsRepository(
      rows: [
        for (var i = 0; i < 120; i++) ['Row $i', 'Done'],
      ],
    );
    final saver = FakeFileSaver();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      reports: reports,
      saver: saver,
      projects: FakeProjectsRepository(projects: [project(4, name: 'Apollo')]),
    );
    await tester.tap(find.text('Reports').first);
    await settle(tester);
    expect(find.byType(ReportsScreen), findsOneWidget);
    expect(find.text('Tasks report'), findsOneWidget);
    expect(find.text('Row 0'), findsOneWidget);
    expect(find.text('Row 100'), findsNothing);
    expect(find.textContaining('first 100 of 120'), findsOneWidget);

    await choose(tester, 'report-type-tasks', 'Meetings');
    await choose(tester, 'report-period', 'This month');
    await choose(tester, 'report-project', 'Apollo');
    final now = DateTime.now();
    final query = ReportQuery(
      type: ReportType.meetings,
      from: DateTime(now.year, now.month),
      to: DateTime(now.year, now.month + 1, 0),
      projectId: 4,
    );
    expect(reports.previews.last, query);

    for (final f in ReportFormat.values) {
      await tester.tap(find.byKey(ValueKey('download-${f.name}')));
      await settle(tester);
    }
    expect(reports.files, [for (final f in ReportFormat.values) (query, f)]);
    final day = formatApiDate(now);
    expect(saver.saved, [
      'meetings-report-$day.csv',
      'meetings-report-$day.docx',
      'meetings-report-$day.pdf',
    ]);
    await drainToasts(tester);
  });

  testWidgets('a failed download toasts and can be retried', (tester) async {
    final reports = FakeReportsRepository()
      ..failNext = const ApiException(
        kind: ApiErrorKind.server,
        statusCode: 500,
        message: 'Boom',
      );
    final saver = FakeFileSaver();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      reports: reports,
      saver: saver,
    );
    await go(tester, '/reports');
    expect(find.text('Nothing to report'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('download-pdf')));
    await settle(tester);
    expect(find.text('Report not downloaded'), findsOneWidget);
    expect(saver.saved, isEmpty);
    await drainToasts(tester);
    await tester.tap(find.byKey(const ValueKey('download-pdf')));
    await settle(tester);
    expect(saver.saved, hasLength(1));
    await drainToasts(tester);
  });

  testWidgets('Team is only for people who see the team; fits a phone', (
    tester,
  ) async {
    final reports = FakeReportsRepository(
      rows: const [
        ['A long title that needs several lines on a phone', 'Done'],
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: memberUser()),
      reports: reports,
      size: const Size(390, 844),
    );
    await go(tester, '/reports?type=team');
    expect(reports.previews.last.type, ReportType.tasks);
    await tester.tap(find.byKey(const ValueKey('report-type-tasks')));
    await settle(tester);
    expect(find.text('Meetings'), findsOneWidget);
    expect(find.text('Team'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
