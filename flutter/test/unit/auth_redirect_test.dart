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
  });

  test('safeFrom rejects off-site and loop targets', () {
    expect(safeFrom('https://evil.com'), isNull);
    expect(safeFrom('//evil.com'), isNull);
    expect(safeFrom('/login'), isNull);
    expect(safeFrom(''), isNull);
    expect(safeFrom('/tasks'), '/tasks');
  });
}
