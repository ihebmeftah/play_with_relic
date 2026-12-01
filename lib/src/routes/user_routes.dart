import 'package:relic/relic.dart';

import '../controllers/user_controller.dart';

/// Mounts the user resource under `/users` of the router it is injected in.
class UserRoutes implements RouterInjectable {
  UserRoutes(this._controller, {this.auth});

  final UserController _controller;

  /// Optional middleware scoped to this resource only (e.g. auth).
  final Middleware? auth;

  @override
  void injectIn(RelicRouter router) {
    final users = router.group('/users')
      ..get('/', _controller.index)
      ..post('/', _controller.store)
      ..get('/:id', _controller.show)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    if (auth != null) users.use('/', auth!);
  }
}
