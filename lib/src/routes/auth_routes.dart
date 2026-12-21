import 'package:relic/relic.dart';

import '../controllers/auth_controller.dart';

/// Mounts `/auth`. Middleware is applied per route (login is public).
class AuthRoutes implements RouterInjectable {
  AuthRoutes(
    this._controller, {
    required this.authenticated,
    required this.adminOnly,
  });

  final AuthController _controller;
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
      ..get('/me', authenticated(_controller.me));
  }
}
