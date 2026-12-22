import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/auth/views/login_screen.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/settings/models/session.dart';
import 'package:taskflow/features/settings/models/settings_requests.dart';
import 'package:taskflow/features/settings/views/settings_screen.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;
import 'inbox_flow_test.dart' show go;

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await settle(tester);
}

const _validation = ApiException(
  kind: ApiErrorKind.validation,
  message: 'Validation failed',
  fieldErrors: {'currentPassword': 'Current password is incorrect'},
);

void main() {
  testWidgets('sidebar Settings opens the profile tab', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: testUser));
    await tester.tap(find.text('Settings').first);
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Personal details'), findsOneWidget);
    expect(find.text('Upload photo'), findsOneWidget);
  });

  testWidgets('profile: saving updates the signed-in user', (tester) async {
    final settings = FakeSettingsRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings');

    await enter(tester, 'Full name', 'Ada King');
    await enter(tester, 'Email', 'ada.king@example.com');
    await tapText(tester, 'Save changes');

    expect(settings.profileUpdates.single.toJson(), {
      'name': 'Ada King',
      'email': 'ada.king@example.com',
    });
    expect(find.text('Profile updated'), findsOneWidget);
    // The shell (user menu initials) follows the session user.
    expect(find.text('AK'), findsWidgets);
    await drainToasts(tester);
  });

  testWidgets('profile: a taken email shows the server error inline', (
    tester,
  ) async {
    final settings = FakeSettingsRepository()
      ..failNext = const ApiException(
        kind: ApiErrorKind.validation,
        message: 'Validation failed',
        fieldErrors: {'email': 'Email is already in use'},
      );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings');
    await enter(tester, 'Email', 'bob@example.com');
    await tapText(tester, 'Save changes');
    expect(find.text('Email is already in use'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('photo: upload, refuse a big file, remove', (tester) async {
    final picker = FakeImagePicker(
      PickedImage(name: 'me.png', bytes: Uint8List.fromList([1, 2, 3])),
    );
    final settings = FakeSettingsRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
      picker: picker,
    );
    await go(tester, '/settings');

    await tapText(tester, 'Upload photo');
    expect(settings.uploads.single.name, 'me.png');
    expect(find.text('Photo updated'), findsOneWidget);
    expect(find.text('Change photo'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
    await drainToasts(tester);

    picker.next = PickedImage(
      name: 'huge.jpg',
      bytes: Uint8List(0),
      size: PickedImage.maxBytes + 1,
    );
    await tapText(tester, 'Change photo');
    expect(settings.uploads, hasLength(1)); // never sent
    expect(find.text('The image must be 2 MB or smaller.'), findsOneWidget);
    await drainToasts(tester);

    await tapText(tester, 'Remove');
    expect(find.text('Photo removed'), findsOneWidget);
    expect(find.text('Upload photo'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('password: wrong current inline, then success clears', (
    tester,
  ) async {
    final settings = FakeSettingsRepository(
      sessions: [session(1, current: true), session(2)],
    )..failNext = _validation;
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings?tab=password');

    await enter(tester, 'Current password', 'wrong-pass');
    await enter(tester, 'New password', 'brand-new-pass-1');
    await enter(tester, 'Confirm new password', 'brand-new-pass-1');
    await tapText(tester, 'Update password');
    expect(find.text('Current password is incorrect'), findsOneWidget);
    await drainToasts(tester);

    await enter(tester, 'Current password', 'right-pass');
    await tapText(tester, 'Update password');
    expect(settings.passwordChanges.last.toJson(), {
      'currentPassword': 'right-pass',
      'newPassword': 'brand-new-pass-1',
    });
    expect(find.text('Password changed'), findsOneWidget);
    expect(find.text('right-pass'), findsNothing); // fields cleared
    await drainToasts(tester);
  });

  testWidgets('password: confirmation must match (no request)', (tester) async {
    final settings = FakeSettingsRepository();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings?tab=password');
    await enter(tester, 'Current password', 'old-pass-1');
    await enter(tester, 'New password', 'brand-new-pass-1');
    await enter(tester, 'Confirm new password', 'something-else');
    await tapText(tester, 'Update password');
    expect(find.text("Passwords don't match"), findsOneWidget);
    expect(settings.passwordChanges, isEmpty);
  });

  testWidgets('sessions: list, sign out one, sign out all others', (
    tester,
  ) async {
    final settings = FakeSettingsRepository(
      sessions: [
        session(1, current: true, online: true),
        session(
          2,
          label: 'Safari on iOS',
          type: DeviceType.mobile,
          location: 'Tunis, Tunisia',
        ),
        session(3, label: 'Firefox on Windows', location: null),
      ],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings?tab=sessions');

    expect(find.text('This device'), findsOneWidget);
    expect(find.text('Active now'), findsOneWidget);
    expect(find.text('Tunis, Tunisia · 203.0.113.7'), findsOneWidget);
    expect(find.text('Unknown location · 203.0.113.7'), findsOneWidget);
    expect(find.text('Last active 2 h ago'), findsNWidgets(2));
    expect(find.text('Sign out'), findsNWidgets(2)); // not on this device

    // One device, after confirming.
    await tester.tap(find.text('Sign out').first);
    await settle(tester);
    expect(find.text('Sign out this device?'), findsOneWidget);
    await tester.tap(find.text('Sign out').last); // dialog button
    await settle(tester);
    expect(settings.revoked, [2]);
    expect(find.text('Safari on iOS'), findsNothing);
    expect(find.text('Safari on iOS signed out'), findsOneWidget);
    await drainToasts(tester);

    // All the others.
    await tapText(tester, 'Sign out all other devices');
    expect(find.text('Sign out all other devices?'), findsOneWidget);
    await tapText(tester, 'Sign out all');
    expect(settings.revoked, [2, 3]);
    expect(find.text('Firefox on Windows'), findsNothing);
    expect(find.text('Sign out all other devices'), findsNothing);
    expect(find.text('Chrome on macOS'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('sessions: load error shows retry, which recovers', (
    tester,
  ) async {
    final settings =
        FakeSettingsRepository(sessions: [session(1, current: true)])
          ..sessionsError = const ApiException(
            kind: ApiErrorKind.network,
            message: "Can't reach the server.",
          );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
    );
    await go(tester, '/settings?tab=sessions');
    expect(find.text('Try again'), findsOneWidget);

    settings.sessionsError = null;
    await tapText(tester, 'Try again');
    expect(find.text('This device'), findsOneWidget);
  });

  testWidgets('socket: new sign-in refreshes the list and toasts', (
    tester,
  ) async {
    final socket = FakeInboxSocket();
    final settings = FakeSettingsRepository(
      sessions: [session(1, current: true)],
    );
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: settings,
      socket: socket,
    );
    await go(tester, '/settings?tab=sessions');
    final calls = settings.sessionsCalls;

    settings.sessions_.add(session(9, label: 'Edge on Windows'));
    socket.emit(
      const SessionsChanged(
        reason: SessionsChangeReason.created,
        device: 'Edge on Windows',
        location: 'Lyon, France',
      ),
    );
    await settle(tester);
    expect(settings.sessionsCalls, greaterThan(calls));
    expect(find.text('Edge on Windows'), findsOneWidget);
    expect(find.text('New sign-in'), findsOneWidget);
    expect(find.text('Edge on Windows · Lyon, France'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('socket: this session ended elsewhere → signed out', (
    tester,
  ) async {
    final socket = FakeInboxSocket();
    final auth = FakeAuthRepository(restored: testUser);
    await pumpApp(tester, auth: auth, socket: socket);

    socket.emit(const SessionRevoked());
    await settle(tester);
    expect(auth.loggedOut, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('You were signed out'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('settings tabs fit a 390px phone', (tester) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: testUser),
      settings: FakeSettingsRepository(
        sessions: [
          session(1, current: true, online: true),
          session(
            2,
            label: 'Chrome Mobile on Android with a very long name',
            type: DeviceType.mobile,
            location:
                'Saint-Rémy-de-Provence, Provence-Alpes-Côte d’Azur, '
                'France',
          ),
        ],
      ),
      size: const Size(390, 844),
    );
    for (final tab in ['profile', 'password', 'sessions']) {
      await go(tester, '/settings?tab=$tab');
      expect(tester.takeException(), isNull, reason: tab);
    }
    expect(find.text('This device'), findsOneWidget);
  });
}
