import '../entities/inbox_event.dart';

/// Delivers [InboxEvent]s to connected clients. The service only knows
/// this interface; the WebSocket hub implements it.
abstract interface class InboxPublisher {
  void publish(InboxEvent event);
}

/// Publishes nothing (unit tests, or no realtime).
class NoopInboxPublisher implements InboxPublisher {
  const NoopInboxPublisher();

  @override
  void publish(InboxEvent event) {}
}
