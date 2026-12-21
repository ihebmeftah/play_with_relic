import 'package:relic/relic.dart';

import '../controllers/department_controller.dart';

/// Mounts the department resource under `/departments`.
class DepartmentRoutes implements RouterInjectable {
  DepartmentRoutes(this._controller, {this.middleware = const []});

  final DepartmentController _controller;

  /// Middleware scoped to this resource, outermost first.
  final List<Middleware> middleware;

  @override
  void injectIn(RelicRouter router) {
    final departments = router.group('/departments')
      ..get('/', _controller.index)
      ..post('/', _controller.store)
      ..get('/:id', _controller.show)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    for (final m in middleware) {
      departments.use('/', m);
    }
  }
}
