import '../entities/account_ref.dart';
import '../entities/realtime_event.dart';

/// Delivers [RealtimeEvent]s to connected clients. Services only know this
/// interface; the WebSocket hub implements it.
abstract interface class RealtimePublisher {
  void publish(RealtimeEvent event);
}

/// Who is connected right now (implemented by the WebSocket hub).
abstract interface class PresenceRegistry {
  bool isOnline(AccountRef account);

  /// The sessions of [account] with an open socket right now.
  Set<int> onlineSessions(AccountRef account);
}

/// What the hub asks and tells about connections (implemented by
/// `PresenceService`).
abstract interface class PresenceListener {
  /// Whether [account] may open a socket (exists, not deactivated).
  Future<bool> canConnect(AccountRef account);

  /// [account]'s first socket opened.
  Future<void> connected(AccountRef account);

  /// [account]'s last socket closed.
  Future<void> disconnected(AccountRef account);
}

/// Publishes nothing (unit tests, or no realtime).
class NoopRealtimePublisher implements RealtimePublisher {
  const NoopRealtimePublisher();

  @override
  void publish(RealtimeEvent event) {}
}

/// Nobody is ever online (unit tests, or no realtime).
class NoPresence implements PresenceRegistry {
  const NoPresence();

  @override
  bool isOnline(AccountRef account) => false;

  @override
  Set<int> onlineSessions(AccountRef account) => const {};
}
