import 'package:relic/relic.dart';

import '../controllers/project_controller.dart';

/// Mounts the project resource under `/projects`.
class ProjectRoutes implements RouterInjectable {
  ProjectRoutes(this._controller, {this.middleware = const []});

  final ProjectController _controller;

  /// Middleware scoped to this resource, outermost first.
  final List<Middleware> middleware;

  @override
  void injectIn(RelicRouter router) {
    final projects = router.group('/projects')
      ..get('/', _controller.index)
      ..post('/', _controller.store)
      ..get('/:id', _controller.show)
      ..get('/:id/attachments/:attachmentId', _controller.attachment)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    for (final m in middleware) {
      projects.use('/', m);
    }
  }
}
