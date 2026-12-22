import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router/auth_redirect.dart';
import 'package:taskflow/features/auth/models/user.dart';

import '../support/fakes.dart';

String? go(AsyncValue<User?> session, String location) =>
    authRedirect(session, Uri.parse(location));

void main() {
  const loading = AsyncLoading<User?>();
  const signedOut = AsyncData<User?>(null);
  final signedIn = AsyncData<User?>(testUser);
  final failed = AsyncError<User?>(Exception('offline'), StackTrace.empty);

  group('while restoring the session', () {
    test('sends everything to splash, keeping the destination', () {
      expect(go(loading, '/'), '/splash');
      expect(go(loading, '/tasks/3'), '/splash?from=%2Ftasks%2F3');
      expect(go(loading, '/splash'), isNull);
    });

    test('a failed restore also stays on splash (retry lives there)', () {
      expect(go(failed, '/'), '/splash');
      expect(go(failed, '/splash'), isNull);
    });
  });

  group('signed out', () {
    test('protected pages redirect to login with from', () {
      expect(go(signedOut, '/'), '/login');
      expect(go(signedOut, '/tasks'), '/login?from=%2Ftasks');
    });

    test('splash forwards its from to login', () {
      expect(go(signedOut, '/splash?from=/tasks'), '/login?from=%2Ftasks');
    });

    test('auth pages are allowed', () {
      expect(go(signedOut, '/login'), isNull);
      expect(go(signedOut, '/register'), isNull);
    });
  });

  group('signed in', () {
    test('leaves auth pages for from, or home', () {
      expect(go(signedIn, '/login'), '/');
      expect(go(signedIn, '/register'), '/');
      expect(go(signedIn, '/splash?from=/tasks'), '/tasks');
      expect(go(signedIn, '/login?from=/tasks%3Fx%3D1'), '/tasks?x=1');
    });

    test('protected pages are allowed', () {
      expect(go(signedIn, '/'), isNull);
      expect(go(signedIn, '/tasks'), isNull);
    });

    test('admins open every page', () {
      expect(go(signedIn, '/team?tab=departments'), isNull);
      expect(go(signedIn, '/inbox?contact=user:5'), isNull);
    });
  });

  group('signed in as a member (permissions)', () {
    AsyncData<User?> as(List<String> permissions) =>
        AsyncData<User?>(memberUser(permissions: permissions));

    test('projects, tasks and settings are open to everyone', () {
      final none = as(const []);
      expect(go(none, '/projects'), isNull);
      expect(go(none, '/projects/7'), isNull);
      expect(go(none, '/tasks'), isNull);
      expect(go(none, '/settings'), isNull);
    });

    test('inbox needs the inbox permission', () {
      expect(go(as(const []), '/inbox'), '/');
      expect(go(as(const []), '/inbox?contact=admin:1'), '/');
      expect(go(as(const ['inbox']), '/inbox'), isNull);
    });

    test('team needs any users.* permission', () {
      expect(go(as(const ['inbox', 'projects.create']), '/team'), '/');
      expect(go(as(const ['users.view']), '/team'), isNull);
      expect(go(as(const ['users.delete']), '/team'), isNull);
    });

    test('a from= the member can\'t open lands on home', () {
      expect(go(as(const []), '/login?from=/team'), '/');
      expect(go(as(const ['users.view']), '/login?from=/team'), '/team');
    });
  });

  test('safeFrom rejects off-site and loop targets', () {
    expect(safeFrom('https://evil.com'), isNull);
    expect(safeFrom('//evil.com'), isNull);
    expect(safeFrom('/login'), isNull);
    expect(safeFrom(''), isNull);
    expect(safeFrom('/tasks'), '/tasks');
  });
}
