import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/di/core_providers.dart';
import 'package:taskflow/core/network/auth_events.dart';
import 'package:taskflow/features/auth/views/login_screen.dart';
import 'package:taskflow/features/auth/views/register_screen.dart';
import 'package:taskflow/features/health/models/health_status.dart';
import 'package:taskflow/features/home/views/home_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

Finder field(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == 'ShadInputFormField',
  ),
);

Future<void> enter(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find.descendant(of: field(label), matching: find.byType(EditableText)),
    text,
  );
}

void main() {
  testWidgets('signed out: opens on login and checks health', (tester) async {
    final health = FakeHealthRepository();
    await pumpApp(tester, auth: FakeAuthRepository(), health: health);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('All systems normal'), findsOneWidget);
  });

  testWidgets('restored session: opens straight on the dashboard', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: testUser));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('Ada'), findsWidgets);
    expect(find.text('Your board is clear'), findsOneWidget);
  });

  testWidgets('login validates locally before calling the API', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);

    await tester.tap(find.text('Sign in'));
    await settle(tester);

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(auth.loginCalls, isEmpty);
  });

  testWidgets('successful login lands on the dashboard', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);

    await enter(tester, 'Email', 'ada@example.com');
    await enter(tester, 'Password', 'secret-pass');
    await tester.tap(find.text('Sign in'));
    await settle(tester);

    expect(auth.loginCalls.single.email, 'ada@example.com');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Welcome back!'), findsOneWidget); // toast
    await drainToasts(tester);
  });

  testWidgets('wrong credentials: inline error, form stays usable', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..onLogin = (_) async => throw invalidCredentials;
    await pumpApp(tester, auth: auth);

    await enter(tester, 'Email', 'ada@example.com');
    await enter(tester, 'Password', 'wrong');
    await tester.tap(find.text('Sign in'));
    await settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Invalid email or password'), findsOneWidget);

    // Can retry immediately.
    auth.onLogin = null;
    await enter(tester, 'Password', 'right');
    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('register: password confirmation must match', (tester) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);

    await tester.tap(find.text('Create one'));
    await settle(tester);
    expect(find.byType(RegisterScreen), findsOneWidget);

    await enter(tester, 'Full name', 'Ada Lovelace');
    await enter(tester, 'Email', 'ada@example.com');
    await enter(tester, 'Password', 'secret-pass');
    await enter(tester, 'Confirm password', 'different');
    await tester.tap(find.text('Create account'));
    await settle(tester);

    expect(find.text("Passwords don't match"), findsOneWidget);
    expect(auth.registerCalls, isEmpty);
  });

  testWidgets('register then auto sign-in lands on the dashboard', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);
    await tester.tap(find.text('Create one'));
    await settle(tester);

    await enter(tester, 'Full name', 'Ada Lovelace');
    await enter(tester, 'Email', 'ada@example.com');
    await enter(tester, 'Password', 'secret-pass');
    await enter(tester, 'Confirm password', 'secret-pass');
    await tester.tap(find.text('Create account'));
    await settle(tester);

    expect(auth.registerCalls.single.name, 'Ada Lovelace');
    expect(auth.loginCalls.single.password, 'secret-pass');
    expect(find.byType(HomeScreen), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('sign out from the user menu returns to login', (tester) async {
    final auth = FakeAuthRepository(restored: testUser);
    await pumpApp(tester, auth: auth);

    await tester.tap(find.text('AL').first); // avatar initials
    await settle(tester);
    await tester.tap(find.text('Sign out'));
    await settle(tester);

    expect(auth.loggedOut, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('compact (phone) layouts render without overflow', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(),
      size: const Size(390, 844),
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text('Create one'));
    await settle(tester);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('compact dashboard renders without overflow', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      size: const Size(390, 844),
    );
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a 401 on an authenticated call ends the session', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: testUser));
    expect(find.byType(HomeScreen), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    container.read(authEventBusProvider).emit(AuthEvent.sessionExpired);
    await settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Session expired'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('server down on first open: warning toast, app usable', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(),
      health: FakeHealthRepository(const HealthStatus.unreachable()),
    );
    expect(find.text("Can't reach the server"), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    await drainToasts(tester);
  });
}
