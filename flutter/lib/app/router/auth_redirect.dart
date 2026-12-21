import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/models/user.dart';

/// Route guard, as a pure function of the session so it is unit-testable.
///
/// - Session not resolved yet (restoring / restore failed) → `/splash`.
/// - Signed out → `/login` (remembering where the user was going).
/// - Signed in on splash/login/register → where they were going, or `/`.
String? authRedirect(AsyncValue<User?> session, Uri uri) {
  final path = uri.path;
  final isSplash = path == '/splash';
  final isAuthPage = path == '/login' || path == '/register';
  final from = safeFrom(uri.queryParameters['from']);

  // Where the user wants to end up, carried through splash/login.
  final destination = (isSplash || isAuthPage) ? from : _location(uri);

  if (session is! AsyncData<User?>) {
    return isSplash ? null : _withFrom('/splash', destination);
  }

  final signedIn = session.value != null;
  if (!signedIn) {
    return isAuthPage ? null : _withFrom('/login', destination);
  }
  return (isSplash || isAuthPage) ? (from ?? '/') : null;
}

/// Accepts only in-app paths, so `?from=` can't redirect off-site.
String? safeFrom(String? value) {
  if (value == null || value.isEmpty) return null;
  if (!value.startsWith('/') || value.startsWith('//')) return null;
  if (value.startsWith('/splash') ||
      value.startsWith('/login') ||
      value.startsWith('/register')) {
    return null;
  }
  return value;
}

String? _location(Uri uri) => uri.path == '/' ? null : uri.toString();

String _withFrom(String path, String? from) => from == null
    ? path
    : Uri(path: path, queryParameters: {'from': from}).toString();
