import 'dart:async';

/// Broadcast between the API's server processes: Redis pub/sub in
/// production ([RedisMessageBus]), [LocalMessageBus] for one process.
///
/// Every message published reaches every subscriber, the publisher's own
/// process included. Messages are strings (JSON).
abstract interface class MessageBus {
  /// `true` when other processes may be listening (Redis). The realtime
  /// hub then shares presence with them.
  bool get distributed;

  void publish(String message);

  Stream<String> get messages;

  Future<void> close();
}

/// One process: [publish] delivers synchronously to [messages].
class LocalMessageBus implements MessageBus {
  final _controller = StreamController<String>.broadcast(sync: true);

  @override
  bool get distributed => false;

  @override
  void publish(String message) {
    if (!_controller.isClosed) _controller.add(message);
  }

  @override
  Stream<String> get messages => _controller.stream;

  @override
  Future<void> close() => _controller.close();
}

/// Several "servers" inside one test process: each [connect]ion is a
/// distributed bus, and a message published on one reaches all of them
/// (asynchronously, like Redis).
class InMemoryBroker {
  final _buses = <_BrokerBus>[];

  MessageBus connect() {
    final bus = _BrokerBus(this);
    _buses.add(bus);
    return bus;
  }

  void _deliver(String message) {
    for (final bus in [..._buses]) {
      scheduleMicrotask(() => bus._receive(message));
    }
  }
}

class _BrokerBus implements MessageBus {
  _BrokerBus(this._broker);

  final InMemoryBroker _broker;
  final _controller = StreamController<String>.broadcast();

  @override
  bool get distributed => true;

  @override
  void publish(String message) => _broker._deliver(message);

  void _receive(String message) {
    if (!_controller.isClosed) _controller.add(message);
  }

  @override
  Stream<String> get messages => _controller.stream;

  @override
  Future<void> close() async {
    _broker._buses.remove(this);
    await _controller.close();
  }
}
