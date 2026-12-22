import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/auth/views/login_screen.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/inbox/views/inbox_screen.dart';
import 'package:taskflow/features/inbox/views/widgets/thread_view.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

const ada = AccountRef(role: UserRole.user, id: 5);
const bob = AccountRef(role: UserRole.user, id: 6);

Finder navBadge() => find.byKey(const ValueKey('nav-badge-Inbox'));

Future<void> go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
      .read(appRouterProvider)
      .go(location);
  await settle(tester);
}

/// Ada sent two unseen messages; Bob has never been messaged.
FakeInboxRepository seeded() {
  final repo = FakeInboxRepository(
    contacts: [
      contact(5, name: 'Ada Lovelace'),
      contact(6, name: 'Bob Builder'),
    ],
  );
  repo.threads[ada] = [
    repo.message(1, testMe, ada, 'Can you review the brief?', seen: true),
    repo.message(2, ada, testMe, 'Sure, on it'),
    repo.message(3, ada, testMe, 'Done!'),
  ];
  return repo;
}

void main() {
  testWidgets('unread badge, list, open thread marks it seen', (tester) async {
    final repo = seeded();
    final socket = FakeInboxSocket();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: repo,
      socket: socket,
    );
    expect(socket.starts, 1); // connected app-wide once signed in
    expect(
      find.descendant(of: navBadge(), matching: find.text('2')),
      findsOneWidget,
    );

    await tester.tap(find.text('Inbox').first);
    await settle(tester);
    expect(find.byType(InboxScreen), findsOneWidget);
    expect(find.text('Pick a conversation'), findsOneWidget);
    expect(find.text('Done!'), findsOneWidget); // preview
    expect(find.text('Say hello 👋'), findsOneWidget); // Bob

    await tester.tap(find.text('Ada Lovelace'));
    await settle(tester);
    expect(find.byType(ThreadView), findsOneWidget);
    expect(find.text('Sure, on it'), findsOneWidget);
    expect(repo.marked, [ada]);
    // My seen message shows the double tick and a "Seen" label.
    expect(find.byKey(const ValueKey('tick-1-seen')), findsOneWidget);
    expect(find.textContaining('Seen '), findsOneWidget);

    // The server confirms over the socket: badges clear.
    socket.emit(
      MessagesSeen(
        reader: testMe,
        sender: ada,
        messageIds: const {2, 3},
        readAt: DateTime.now(),
      ),
    );
    await settle(tester);
    expect(navBadge(), findsNothing);
  });

  testWidgets('a live message bumps the list and the badge', (tester) async {
    final socket = FakeInboxSocket();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: seeded(),
      socket: socket,
    );
    await go(tester, '/inbox');

    socket.emit(
      MessageReceived(
        Message(
          id: 50,
          sender: bob,
          recipient: testMe,
          body: 'Lunch?',
          createdAt: DateTime.now(),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Lunch?'), findsOneWidget);
    expect(
      find.descendant(of: navBadge(), matching: find.text('3')),
      findsOneWidget,
    );
    // Bob moved to the top of the list.
    final bobY = tester.getTopLeft(find.text('Bob Builder')).dy;
    final adaY = tester.getTopLeft(find.text('Ada Lovelace')).dy;
    expect(bobY, lessThan(adaY));
  });

  testWidgets('send a message; the receipt flips it to seen', (tester) async {
    final repo = seeded();
    final socket = FakeInboxSocket();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: repo,
      socket: socket,
    );
    await go(tester, '/inbox?contact=user:6');
    expect(find.text('No messages yet'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('message-input')),
        matching: find.byType(EditableText),
      ),
      '  Hi Bob  ',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send-message')));
    await settle(tester);

    expect(repo.sent.single, (bob, 'Hi Bob'));
    expect(find.text('Hi Bob'), findsWidgets); // bubble (+ list preview)
    final id = repo.threads[bob]!.single.id;
    expect(find.byKey(ValueKey('tick-$id-sent')), findsOneWidget);

    socket.emit(
      MessagesSeen(
        reader: bob,
        sender: testMe,
        messageIds: {id},
        readAt: DateTime.now(),
      ),
    );
    await settle(tester);
    expect(find.byKey(ValueKey('tick-$id-seen')), findsOneWidget);
    expect(find.textContaining('Seen '), findsOneWidget);
  });

  testWidgets('older messages load on demand', (tester) async {
    final repo = FakeInboxRepository(contacts: [contact(5, name: 'Ada')]);
    repo.threads[ada] = [
      for (var i = 1; i <= 55; i++)
        repo.message(i, ada, testMe, 'Message $i', seen: true),
    ];
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: repo,
    );
    await go(tester, '/inbox?contact=user:5');
    expect(find.text('Message 55'), findsWidgets); // bubble + preview

    final threadScroll = find
        .descendant(
          of: find.byType(ThreadView),
          matching: find.byType(Scrollable),
        )
        .first;
    final loadOlder = find.text('Load older messages');
    await tester.scrollUntilVisible(loadOlder, 400, scrollable: threadScroll);
    await tester.tap(loadOlder);
    await settle(tester);
    expect(find.text('Load older messages'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Message 1'),
      400,
      scrollable: threadScroll,
    );
    expect(find.text('Message 1'), findsOneWidget);
  });

  testWidgets('phone: list, then thread with a back button', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: seeded(),
      size: const Size(390, 844),
    );
    // The sidebar is hidden on phones: the menu button carries a dot.
    expect(find.byKey(const ValueKey('menu-unread-dot')), findsOneWidget);

    await go(tester, '/inbox');
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.byType(ThreadView), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Ada Lovelace'));
    await settle(tester);
    expect(find.byType(ThreadView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thread header shows presence; deactivated contact is '
      'read-only', (tester) async {
    final socket = FakeInboxSocket();
    final repo = FakeInboxRepository(
      contacts: [
        contact(5, name: 'Ada Lovelace', online: true),
        contact(6, name: 'Bob Builder', isActive: false),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      inbox: repo,
      socket: socket,
    );
    await go(tester, '/inbox?contact=user:5');
    final header = find.byKey(const ValueKey('thread-presence'));
    expect(
      find.descendant(of: header, matching: find.text('Online')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('online-dot')), findsWidgets);

    socket.emit(
      PresenceUpdate(account: ada, online: false, lastSeenAt: DateTime.now()),
    );
    await settle(tester);
    expect(
      find.descendant(of: header, matching: find.text('Last seen just now')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('online-dot')), findsNothing);

    await go(tester, '/inbox?contact=user:6');
    expect(find.byKey(const ValueKey('message-input')), findsNothing);
    expect(find.textContaining('This account is deactivated'), findsOneWidget);
  });

  testWidgets('deactivated over the socket: signed out with a toast', (
    tester,
  ) async {
    final socket = FakeInboxSocket();
    final auth = FakeAuthRepository(restored: testUser);
    await pumpApp(tester, auth: auth, inbox: seeded(), socket: socket);

    socket.emit(const AccountDeactivated());
    await settle(tester);
    expect(auth.loggedOut, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Your account has been deactivated'), findsOneWidget);
    expect(socket.stops, greaterThan(0));
    await drainToasts(tester);
  });
}
