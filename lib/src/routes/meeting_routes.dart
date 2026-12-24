import 'package:relic/relic.dart';

import '../controllers/meeting_controller.dart';

/// Mounts the meeting resource under `/meetings`.
class MeetingRoutes implements RouterInjectable {
  MeetingRoutes(
    this._controller, {
    required this.authenticated,
    required this.canSchedule,
  });

  final MeetingController _controller;

  /// Any signed-in account (the service scopes what they see).
  final Middleware authenticated;

  /// 403 without `meetings.create`.
  final Middleware canSchedule;

  @override
  void injectIn(RelicRouter router) {
    Handler write(Handler h) => authenticated(canSchedule(h));
    router.group('/meetings')
      ..get('/people', write(_controller.people))
      ..post('/', write(_controller.store))
      ..get('/:id', authenticated(_controller.show))
      ..anyOf({Method.put, Method.patch}, '/:id', write(_controller.update))
      ..delete('/:id', write(_controller.destroy));
  }
}
