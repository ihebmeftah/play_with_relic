import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/calendar/models/calendar.dart';
import 'package:taskflow/features/calendar/views/calendar_screen.dart';
import 'package:taskflow/features/inbox/models/inbox.dart' show AccountRef;
import 'package:taskflow/features/projects/models/project.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;
import 'tasks_flow_test.dart' show go;

final today = dayOf(DateTime.now());
final nine = DateTime(today.year, today.month, today.day, 9);

Finder dayCell(DateTime d) =>
    find.byKey(ValueKey('day-${DateFormat('yyyy-MM-dd').format(d)}'));

Finder inPanel(String text) => find.descendant(
  of: find.byKey(const ValueKey('day-panel')),
  matching: find.text(text),
);

FakeCalendarRepository calendar({List<Meeting> meetings = const []}) =>
    FakeCalendarRepository(
      data: CalendarData(
        projects: [
          ProjectSummary(
            id: 1,
            name: 'Apollo',
            status: ProjectStatus.active,
            startDate: today,
            dueDate: addDays(today, 1),
          ),
        ],
        tasks: [task(1, title: 'Write brief', dueDate: today)],
        meetings: meetings,
      ),
      invitable: [
        person(1, 'Ada', role: UserRole.admin),
        person(5, 'Bea'),
        person(6, 'Cy'),
      ],
    );

/// Picks [option] in the open select.
Future<void> pick(WidgetTester tester, String option) async {
  await tester.ensureVisible(find.text(option).last);
  await tester.tap(find.text(option).last);
  await settle(tester);
}

void main() {
  testWidgets('sidebar Calendar shows the day; filters hide a kind', (
    tester,
  ) async {
    final repo = calendar(meetings: [meeting(1, startsAt: nine)]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      calendar: repo,
    );
    await tester.tap(find.text('Calendar').first);
    await settle(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);

    expect(find.text('Start: Apollo'), findsOneWidget);
    expect(find.text('Due: Apollo'), findsOneWidget);
    expect(inPanel('Apollo starts'), findsOneWidget);
    expect(inPanel('Write brief'), findsOneWidget);
    expect(inPanel('Sync'), findsOneWidget);
    expect(inPanel('09:00 – 10:00'), findsOneWidget);
    expect(inPanel('Apollo is due'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('show-tasks')));
    await settle(tester);
    expect(find.text('Write brief'), findsNothing);
    expect(inPanel('Sync'), findsOneWidget);

    // The number, not an entry on the day.
    await tester.tapAt(
      tester.getTopLeft(dayCell(addDays(today, 1))) + const Offset(12, 12),
    );
    await settle(tester);
    expect(inPanel('Apollo is due'), findsOneWidget);
    expect(inPanel('Sync'), findsNothing);
  });

  testWidgets('next month loads its six weeks', (tester) async {
    final repo = calendar();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      calendar: repo,
    );
    await go(tester, '/calendar');
    await tester.tap(find.byKey(const ValueKey('next-month')));
    await settle(tester);
    final next = DateTime(today.year, today.month + 1);
    final days = monthGrid(next);
    expect(repo.ranges.last, (days.first, days.last));
    expect(find.text(DateFormat('MMMM y').format(next)), findsOneWidget);
  });

  testWidgets('schedule a meeting with required and optional people', (
    tester,
  ) async {
    final repo = calendar();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      calendar: repo,
      size: const Size(1440, 1400),
    );
    await go(tester, '/calendar');
    await tester.tap(find.text('New meeting'));
    await settle(tester);
    await tester.tap(find.text('Schedule'));
    await settle(tester);
    expect(find.text('Enter a title'), findsOneWidget);

    await enter(tester, 'Title', 'Planning');
    await tester.tap(find.text('Invite someone'));
    await settle(tester);
    // The organizer is not offered.
    expect(find.textContaining('Ada ·'), findsNothing);
    await pick(tester, 'Bea · Bea@example.com');
    await tester.tap(find.text('Invite someone'));
    await settle(tester);
    await pick(tester, 'Cy · Cy@example.com');
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('attendee-user:6')),
        matching: find.text('Required'),
      ),
    );
    await settle(tester);
    await pick(tester, 'Optional');

    await tester.tap(find.text('Schedule'));
    await settle(tester);
    final (id, request) = repo.saved.single;
    expect(id, isNull);
    expect(request.title, 'Planning');
    expect(dayOf(request.startsAt), today);
    expect(
      request.endsAt.difference(request.startsAt),
      const Duration(hours: 1),
    );
    expect(request.attendees, {
      const AccountRef(role: UserRole.user, id: 5): true,
      const AccountRef(role: UserRole.user, id: 6): false,
    });
    expect(find.text('Meeting scheduled'), findsOneWidget);
    expect(inPanel('Planning'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('edit keeps odd times and people; a 422 stays open; delete', (
    tester,
  ) async {
    final start = nine.add(const Duration(minutes: 7));
    final repo = calendar(
      meetings: [
        meeting(
          7,
          startsAt: start,
          length: const Duration(minutes: 50),
          organizer: person(1, 'Ada', role: UserRole.admin),
          attendees: [Attendee(person: person(5, 'Bea'), required: false)],
        ),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      calendar: repo,
      size: const Size(1440, 1400),
    );
    await go(tester, '/calendar');
    await tester.tap(inPanel('Sync'));
    await settle(tester);
    expect(find.text('Edit meeting'), findsOneWidget);

    repo.failNext = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 422,
      message: 'Invalid',
      fieldErrors: {'attendees': 'Someone left'},
    );
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Someone left'), findsOneWidget);
    expect(find.text('Edit meeting'), findsOneWidget);
    await drainToasts(tester);

    await enter(tester, 'Title', 'Sync 2');
    await tester.tap(find.text('Save'));
    await settle(tester);
    final (id, request) = repo.saved.single;
    expect(id, 7);
    expect(request.title, 'Sync 2');
    expect(request.startsAt, start);
    expect(request.endsAt, start.add(const Duration(minutes: 50)));
    expect(request.attendees, {
      const AccountRef(role: UserRole.user, id: 5): false,
    });
    await drainToasts(tester);

    await tester.tap(inPanel('Sync 2'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    await tester.tap(find.text('Delete').last);
    await settle(tester);
    expect(repo.deleted, [7]);
    await drainToasts(tester);
  });

  testWidgets('an invited member reads the meeting, no New button', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: memberUser()),
      calendar: calendar(
        meetings: [
          meeting(
            1,
            startsAt: nine,
            canEdit: false,
            location: 'Room 2',
            organizer: person(1, 'Ada', role: UserRole.admin),
            attendees: [
              Attendee(person: person(2, 'Bob'), required: true),
              Attendee(person: person(5, 'Bea'), required: false),
            ],
          ),
        ],
      ),
    );
    await go(tester, '/calendar');
    expect(find.text('New meeting'), findsNothing);
    await tester.tap(inPanel('Sync'));
    await settle(tester);
    expect(find.text('Organised by Ada'), findsOneWidget);
    expect(find.text('Required: Bob'), findsOneWidget);
    expect(find.text('Optional: Bea'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('meetings.create gives a member the New button', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(
        restored: memberUser(permissions: ['meetings.create']),
      ),
    );
    await go(tester, '/calendar');
    expect(find.text('New meeting'), findsOneWidget);
  });

  testWidgets('calendar and meeting form fit a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      size: const Size(390, 844),
      calendar: calendar(
        meetings: [
          meeting(
            1,
            title: 'A rather long meeting title that has to wrap somewhere',
            startsAt: nine,
            attendees: [
              Attendee(
                person: person(5, 'Beatrice Longlastname-Somebody'),
                required: true,
              ),
            ],
          ),
        ],
      ),
    );
    await go(tester, '/calendar');
    expect(tester.takeException(), isNull);
    final entry = inPanel(
      'A rather long meeting title that has to wrap somewhere',
    );
    await tester.ensureVisible(entry);
    await settle(tester);
    await tester.tap(entry);
    await settle(tester);
    expect(find.text('Edit meeting'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
