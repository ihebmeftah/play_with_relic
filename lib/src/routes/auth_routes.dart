import 'package:relic/relic.dart';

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
  });

  final AuthController _controller;
  final ProfileController _profile;
  final SessionController _sessions;
  final Middleware authenticated;
  final Middleware adminOnly;

  @override
  void injectIn(RelicRouter router) {
    router.group('/auth')
      ..post('/login', _controller.login)
      ..post('/register', _controller.register)
      // Public: the access token may already be expired when these run.
      ..post('/refresh', _controller.refresh)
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
