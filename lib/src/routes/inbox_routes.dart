import 'package:relic/relic.dart';

import '../controllers/inbox_controller.dart';
import '../realtime/realtime_hub.dart';

/// Mounts the inbox under `/inbox`. REST routes need [authenticated]
/// (admins and users alike); the WebSocket authenticates with its first
/// frame instead (see [RealtimeHub]).
class InboxRoutes implements RouterInjectable {
  InboxRoutes(this._controller, this._hub, {required this.authenticated});

  final InboxController _controller;
  final RealtimeHub _hub;
  final Middleware authenticated;

  @override
  void injectIn(RelicRouter router) {
    const thread = '/conversations/:role/:contactId';
    router.group('/inbox')
      ..get('/ws', _hub.upgrade)
      ..get('/conversations', authenticated(_controller.conversations))
      ..get('/unread-count', authenticated(_controller.unreadCount))
      ..get('$thread/messages', authenticated(_controller.messages))
      ..post('$thread/messages', authenticated(_controller.send))
      ..delete('/messages/:id', authenticated(_controller.destroy))
      ..get(
        '/messages/:id/attachments/:attachmentId',
        authenticated(_controller.attachment),
      )
      ..post('$thread/read', authenticated(_controller.read));
  }
}
