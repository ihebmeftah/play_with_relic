import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/home/views/home_screen.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/team/views/team_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;

Future<void> openTeam(WidgetTester tester) async {
  await tester.tap(find.text('Team').first);
  await settle(tester);
}

void main() {
  testWidgets('sidebar Team opens the users tab with a paginated list', (
    tester,
  ) async {
    final team = FakeTeamRepository(
      departments: [department(1, 'Engineering', userCount: 1)],
      members: [
        member(1, name: 'Ada Lovelace', departmentId: 1),
        for (var i = 2; i <= 12; i++) member(i),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);

    expect(find.byType(TeamScreen), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('Engineering'), findsWidgets);
    expect(find.text('Showing 1–10 of 12'), findsOneWidget);
    expect(find.text('Page 1 of 2'), findsOneWidget);

    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Showing 11–12 of 12'), findsOneWidget);
    expect(find.text('User 12'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsNothing);
  });

  testWidgets('empty list shows an empty state with a CTA', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: FakeTeamRepository(),
    );
    await openTeam(tester);
    expect(find.text('No users yet'), findsOneWidget);
  });

  testWidgets('load error shows retry, which recovers', (tester) async {
    final team = FakeTeamRepository(members: [member(1, name: 'Ada')])
      ..membersError = const ApiException(
        kind: ApiErrorKind.network,
        message: "Can't reach the server.",
      );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);
    expect(find.text('Ada'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Add user'), findsOneWidget); // rest stays usable

    team.membersError = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('add user: success closes the dialog and refreshes', (
    tester,
  ) async {
    final team = FakeTeamRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);

    await tester.tap(find.text('Add user').first);
    await settle(tester);
    await enter(tester, 'Full name', 'Grace Hopper');
    await enter(tester, 'Email', 'grace@example.com');
    await enter(tester, 'Password', 'secret-pass');
    await tester.tap(find.text('Create user'));
    await settle(tester);

    expect(team.createdMembers.single.email, 'grace@example.com');
    expect(team.createdMembers.single.departmentId, isNull);
    expect(find.text('Create user'), findsNothing); // dialog closed
    expect(find.text('Grace Hopper'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('add user: 409/422 stay in the dialog with field errors', (
    tester,
  ) async {
    final team = FakeTeamRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);
    team.failNext = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 422,
      message: 'Validation failed',
      fieldErrors: {'email': 'Email is already in use'},
    );

    await tester.tap(find.text('Add user').first);
    await settle(tester);
    await enter(tester, 'Full name', 'Grace');
    await enter(tester, 'Email', 'taken@example.com');
    await enter(tester, 'Password', 'secret-pass');
    await tester.tap(find.text('Create user'));
    await settle(tester);

    expect(find.text('Email is already in use'), findsOneWidget);
    expect(find.text('Create user'), findsOneWidget); // still open
    await drainToasts(tester);
  });

  testWidgets('delete user asks first, then removes it', (tester) async {
    final team = FakeTeamRepository(members: [member(1, name: 'Ada')]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);

    await tester.tap(find.byIcon(LucideIcons.trash2).first);
    await settle(tester);
    expect(find.text('Delete Ada?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'Delete'));
    await settle(tester);

    expect(team.deletedMembers, [1]);
    expect(find.text('No users yet'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('departments tab: list and create', (tester) async {
    final team = FakeTeamRepository(
      departments: [department(1, 'Engineering', userCount: 3)],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);
    await tester.tap(find.text('Departments'));
    await settle(tester);

    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('3 users'), findsOneWidget);

    await tester.tap(find.text('Add department'));
    await settle(tester);
    await enter(tester, 'Name', 'Sales');
    await tester.tap(find.text('Create department'));
    await settle(tester);

    expect(team.createdDepartments.single.name, 'Sales');
    expect(find.text('Sales'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('members without a users permission get no Team page', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: memberUser()));
    expect(find.text('Team'), findsNothing); // not in the sidebar
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
        .read(appRouterProvider)
        .go('/team');
    await settle(tester);
    expect(find.byType(TeamScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget); // redirected
  });

  testWidgets('team page fits a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: FakeTeamRepository(
        departments: [department(1, 'Engineering')],
        members: [member(1, name: 'Ada Lovelace', departmentId: 1)],
      ),
      size: const Size(390, 844),
    );
    // No sidebar on phones: navigate through the app's router.
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
        .read(appRouterProvider)
        .go('/team');
    await settle(tester);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('presence: online dot, last seen, never signed in; live update', (
    tester,
  ) async {
    final socket = FakeInboxSocket();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      socket: socket,
      team: FakeTeamRepository(
        members: [
          member(1, name: 'Ada', online: true),
          member(
            2,
            name: 'Bob',
            lastSeenAt: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          member(3, name: 'Cy'),
          member(4, name: 'Dee', isActive: false),
        ],
      ),
    );
    await openTeam(tester);

    expect(find.byKey(const ValueKey('online-dot')), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Last seen 3 h ago'), findsOneWidget);
    expect(find.text('Never signed in'), findsOneWidget);
    expect(find.text('Deactivated'), findsOneWidget);

    // Ada leaves, Cy arrives.
    socket
      ..emit(
        PresenceUpdate(
          account: const AccountRef(role: UserRole.user, id: 1),
          online: false,
          lastSeenAt: DateTime.now(),
        ),
      )
      ..emit(
        const PresenceUpdate(
          account: AccountRef(role: UserRole.user, id: 3),
          online: true,
        ),
      );
    await settle(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('presence-1')),
        matching: find.text('Last seen just now'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('presence-3')),
        matching: find.text('Online'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('deactivate asks first; activate does not', (tester) async {
    final team = FakeTeamRepository(members: [member(1, name: 'Ada')]);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      team: team,
    );
    await openTeam(tester);

    await tester.tap(find.byKey(const ValueKey('toggle-active-1')));
    await settle(tester);
    expect(find.text('Deactivate Ada?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ShadButton, 'Deactivate'));
    await settle(tester);
    expect(team.statusChanges, [(1, false)]);
    expect(find.text('Deactivated'), findsOneWidget);
    expect(find.text('Ada deactivated'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('toggle-active-1')));
    await settle(tester);
    expect(team.statusChanges, [(1, false), (1, true)]);
    expect(find.text('Deactivated'), findsNothing);
    await drainToasts(tester);
  });
}
