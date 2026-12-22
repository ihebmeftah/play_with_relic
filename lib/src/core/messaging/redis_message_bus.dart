import 'dart:async';

import 'package:dart_valkey/dart_valkey.dart';

import '../redis/redis_connection.dart';
import 'message_bus.dart';

/// [MessageBus] on one Redis pub/sub channel (`<prefix>:realtime`).
/// Publishing uses the shared command connection; receiving needs its own
/// connection (a subscribed connection can't run other commands). The
/// client re-subscribes by itself after a reconnect.
class RedisMessageBus implements MessageBus {
  RedisMessageBus(this._commands, this._subscriber, {String prefix = 'pwr'})
    : channel = '${prefix.endsWith(':') ? prefix : '$prefix:'}realtime' {
    _subscription = _subscriber.messages.listen((m) {
      if (m.type == 'message' && m.channel == channel) {
        final payload = m.message;
        if (payload != null) _controller.add(payload);
      }
    });
    _subscriber.subscribe([channel]);
  }

  final RedisConnection _commands;
  final ValkeySubscriptionClient _subscriber;
  final String channel;
  final _controller = StreamController<String>.broadcast();
  late final StreamSubscription<PubSubMessage> _subscription;

  @override
  bool get distributed => true;

  @override
  void publish(String message) {
    unawaited(
      _commands
          .run((c) => c.publish(channel, message))
          .then<void>(
            (_) {},
            onError: (Object _) {
              // Redis down: the event is lost for other servers (as a socket
              // drop would lose it); clients refetch after reconnecting.
            },
          ),
    );
  }

  @override
  Stream<String> get messages => _controller.stream;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await _subscriber.close();
    await _controller.close();
  }
}
