import 'package:relic/relic.dart';

import '../core/cache/rate_limiter.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/session_controller.dart';

/// Mounts `/auth`. Middleware is applied per route (login is public). The
/// caller's own account (`/me/...`) and devices (`/sessions`) are open to
/// admins and users alike.
class AuthRoutes implements RouterInjectable {
  AuthRoutes(
    this._controller,
    this._profile,
    this._sessions, {
    required this.authenticated,
    required this.adminOnly,
    this.limit,
  });

  /// Per-IP limits of the public sign-in routes (429 past them).
  static const loginLimit = (limit: 20, window: Duration(minutes: 15));
  static const registerLimit = (limit: 10, window: Duration(hours: 1));
  static const refreshLimit = (limit: 60, window: Duration(minutes: 1));

  final AuthController _controller;
  final ProfileController _profile;
  final SessionController _sessions;
  final Middleware authenticated;
  final Middleware adminOnly;

  /// Builds a rate-limit middleware (`null` = no limits).
  final Middleware Function(String name, RateLimit rule)? limit;

  Handler _limited(String name, RateLimit rule, Handler handler) =>
      limit == null ? handler : limit!(name, rule)(handler);

  @override
  void injectIn(RelicRouter router) {
    router.group('/auth')
      ..post('/login', _limited('login', loginLimit, _controller.login))
      ..post(
        '/register',
        _limited('register', registerLimit, _controller.register),
      )
      // Public: the access token may already be expired when these run.
      ..post('/refresh', _limited('refresh', refreshLimit, _controller.refresh))
      ..post('/logout', _controller.logout)
      ..get('/me', authenticated(_controller.me))
      ..patch('/me', authenticated(_profile.updateMe))
      ..post('/me/password', authenticated(_profile.changePassword))
      ..put('/me/avatar', authenticated(_profile.uploadAvatar))
      ..delete('/me/avatar', authenticated(_profile.removeAvatar))
      ..get('/sessions', authenticated(_sessions.list))
      ..delete('/sessions', authenticated(_sessions.revokeOthers))
      ..delete('/sessions/:id', authenticated(_sessions.revoke));
  }
}
