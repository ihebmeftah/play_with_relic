import 'package:relic/relic.dart';

import '../controllers/task_controller.dart';

/// Mounts the task resource under `/tasks`.
class TaskRoutes implements RouterInjectable {
  TaskRoutes(this._controller, {this.middleware = const []});

  final TaskController _controller;

  /// Middleware scoped to this resource, outermost first.
  final List<Middleware> middleware;

  @override
  void injectIn(RelicRouter router) {
    final tasks = router.group('/tasks')
      ..get('/', _controller.index)
      ..post('/', _controller.store)
      ..get('/:id', _controller.show)
      ..get('/:id/attachments/:attachmentId', _controller.attachment)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    for (final m in middleware) {
      tasks.use('/', m);
    }
  }
}
