import 'package:relic/relic.dart';

import '../controllers/attachment_controller.dart';

/// Mounts `/attachments`: staged uploads, attached later by creating or
/// updating a project, a task or a message.
class AttachmentRoutes implements RouterInjectable {
  AttachmentRoutes(this._controller, {required this.authenticated});

  final AttachmentController _controller;
  final Middleware authenticated;

  @override
  void injectIn(RelicRouter router) {
    router.group('/attachments')
      ..post('/', authenticated(_controller.upload))
      ..delete('/:id', authenticated(_controller.discard));
  }
}
