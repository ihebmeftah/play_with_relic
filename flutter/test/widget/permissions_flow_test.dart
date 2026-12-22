import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/features/home/views/home_screen.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/inbox/views/inbox_screen.dart';
import 'package:taskflow/features/tasks/models/task.dart';
import 'package:taskflow/features/team/views/team_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;

Future<void> go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
      .read(appRouterProvider)
      .go(location);
  await settle(tester);
}

/// A network image of `testEnv.apiBaseUrl` + [path].
Finder networkImage(String path) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is NetworkImage &&
      (w.image as NetworkImage).url == 'http://localhost:8080$path',
);

Finder checkbox(String key) => find.byKey(ValueKey('permission-$key'));

void main() {
  group('navigation', () {
    testWidgets('member with inbox only: no Team; Projects/Tasks/Inbox', (
      tester,
    ) async {
      await pumpApp(tester, auth: FakeAuthRepository(restored: memberUser()));
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Team'), findsNothing);
    });

    testWidgets('inbox off: no Inbox entry, /inbox goes home', (tester) async {
      final inbox = FakeInboxRepository(contacts: [contact(5)]);
      await pumpApp(
        tester,
        auth: FakeAuthRepository(
          restored: memberUser(permissions: ['users.view']),
        ),
        inbox: inbox,
      );
      expect(find.text('Inbox'), findsNothing);
      expect(find.text('Team'), findsOneWidget);
      await go(tester, '/inbox');
      expect(find.byType(InboxScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('an account frame reloads the account: Team appears', (
      tester,
    ) async {
      final auth = FakeAuthRepository(restored: memberUser());
      final socket = FakeInboxSocket();
      await pumpApp(tester, auth: auth, socket: socket);
      expect(find.text('Team'), findsNothing);

      auth.restored = memberUser(permissions: ['inbox', 'users.view']);
      socket.emit(const AccountChanged());
      await settle(tester);
      expect(find.text('Team'), findsOneWidget);
    });
  });

  group('team', () {
    testWidgets('users.view: list only; no add/edit/delete, no departments', (
      tester,
    ) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(
          restored: memberUser(permissions: ['users.view']),
        ),
        team: FakeTeamRepository(
          departments: [department(1, 'Engineering')],
          members: [
            member(2, name: 'Bob Member'),
            member(3, name: 'Cy'),
          ],
        ),
      );
      await go(tester, '/team?tab=departments');
      expect(find.byType(TeamScreen), findsOneWidget);
      expect(find.text('Cy'), findsOneWidget);
      expect(find.text('Departments'), findsNothing); // admin only
      expect(find.text('Add user'), findsNothing);
      expect(find.byKey(const ValueKey('edit-member-3')), findsNothing);
      expect(find.byKey(const ValueKey('delete-member-3')), findsNothing);
      expect(find.byKey(const ValueKey('permissions-3')), findsNothing);
    });

    testWidgets('users.update/delete: on others, never on their own row', (
      tester,
    ) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(
          restored: memberUser(
            permissions: ['users.create', 'users.update', 'users.delete'],
          ),
        ),
        team: FakeTeamRepository(
          members: [
            member(2, name: 'Bob Member'),
            member(3, name: 'Cy'),
          ],
        ),
      );
      await go(tester, '/team');
      expect(find.text('Add user'), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-member-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('delete-member-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-member-2')), findsNothing);
      expect(find.byKey(const ValueKey('delete-member-2')), findsNothing);

      // No permissions section for a member (only the admin sets them).
      await tester.tap(find.byKey(const ValueKey('edit-member-3')));
      await settle(tester);
      expect(find.text('Edit user'), findsOneWidget);
      expect(checkbox('inbox'), findsNothing);
    });

    testWidgets('admin: create sends the checked permissions', (tester) async {
      final team = FakeTeamRepository();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        team: team,
      );
      await go(tester, '/team');

      await tester.tap(find.text('Add user').first);
      await settle(tester);
      expect(
        tester.widget<ShadCheckbox>(checkbox('inbox')).value,
        isTrue, // default
      );
      await enter(tester, 'Full name', 'Grace Hopper');
      await enter(tester, 'Email', 'grace@example.com');
      await enter(tester, 'Password', 'secret-pass');
      await tester.ensureVisible(checkbox('tasks.viewAll'));
      await tester.tap(checkbox('tasks.viewAll'));
      await tester.ensureVisible(checkbox('projects.create'));
      await tester.tap(checkbox('projects.create'));
      await tester.pump();
      await tester.tap(find.text('Create user'));
      await settle(tester);

      expect(team.createdMembers.single.toJson()['permissions'], [
        'projects.create',
        'tasks.viewAll',
        'inbox',
      ]);
      expect(find.byKey(const ValueKey('permissions-100')), findsOneWidget);
      expect(find.text('3 permissions'), findsOneWidget);
      await drainToasts(tester);
    });

    testWidgets('admin: edit loads and replaces permissions', (tester) async {
      final team = FakeTeamRepository(
        members: [
          member(3, name: 'Cy', permissions: ['inbox', 'users.view']),
        ],
      );
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        team: team,
      );
      await go(tester, '/team');
      await tester.tap(find.byKey(const ValueKey('edit-member-3')));
      await settle(tester);

      expect(tester.widget<ShadCheckbox>(checkbox('users.view')).value, isTrue);
      await tester.ensureVisible(checkbox('inbox'));
      await tester.tap(checkbox('inbox'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await settle(tester);

      final (id, request) = team.updatedMembers.single;
      expect(id, 3);
      expect(request.toJson()['permissions'], ['users.view']);
      await drainToasts(tester);
    });
  });

  group('tasks', () {
    testWidgets('no task permissions: own tasks, no create, no drag', (
      tester,
    ) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: memberUser()),
        tasks: FakeTasksRepository(tasks: [task(1, title: 'Write brief')]),
      );
      await go(tester, '/tasks');
      expect(find.text('Write brief'), findsOneWidget);
      expect(find.text('Showing the tasks assigned to you.'), findsOneWidget);
      expect(find.text('New task'), findsNothing);
      expect(find.byType(Draggable<Task>), findsNothing);
      expect(find.byIcon(LucideIcons.plus), findsNothing);
    });

    testWidgets('tasks.update + viewAll: cards drag, no hint', (tester) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(
          restored: memberUser(permissions: ['tasks.viewAll', 'tasks.update']),
        ),
        tasks: FakeTasksRepository(tasks: [task(1, title: 'Write brief')]),
      );
      await go(tester, '/tasks');
      expect(find.byType(Draggable<Task>), findsOneWidget);
      expect(find.text('Showing the tasks assigned to you.'), findsNothing);
      expect(find.text('New task'), findsNothing);
    });
  });

  group('avatars', () {
    testWidgets('team list shows member photos', (tester) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        team: FakeTeamRepository(
          members: [
            member(3, name: 'Cy', avatarUrl: '/api/v1/avatars/cy.png'),
            member(4, name: 'Di Ana'),
          ],
        ),
      );
      await go(tester, '/team');
      expect(networkImage('/api/v1/avatars/cy.png'), findsOneWidget);
      expect(find.text('DA'), findsOneWidget); // no photo → initials
    });

    testWidgets('inbox list and thread header show contact photos', (
      tester,
    ) async {
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        inbox: FakeInboxRepository(
          contacts: [
            contact(
              5,
              name: 'Ada Lovelace',
              avatarUrl: '/api/v1/avatars/a.png',
            ),
          ],
        ),
      );
      await go(tester, '/inbox');
      expect(networkImage('/api/v1/avatars/a.png'), findsOneWidget);
      await go(tester, '/inbox?contact=user:5');
      expect(networkImage('/api/v1/avatars/a.png'), findsNWidgets(2));
    });
  });
}
