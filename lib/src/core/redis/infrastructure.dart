import '../../config/app_config.dart';
import '../cache/key_value_store.dart';
import '../cache/redis_key_value_store.dart';
import '../messaging/message_bus.dart';
import '../messaging/redis_message_bus.dart';
import 'redis_connection.dart';

/// The shared store and message bus the app runs on: Redis when
/// `REDIS_URL` is set ([connect]), otherwise in this process's memory
/// ([Infrastructure.inMemory], also the default for tests).
class Infrastructure {
  Infrastructure({required this.store, required this.bus, this.redis});

  factory Infrastructure.inMemory() =>
      Infrastructure(store: MemoryKeyValueStore(), bus: LocalMessageBus());

  /// Connects to Redis per [config] (in memory when it has no URL). Throws
  /// if Redis can't be reached.
  static Future<Infrastructure> connect(RedisConfig config) async {
    final url = config.url;
    if (url == null) return Infrastructure.inMemory();
    final redis = await RedisConnection.open(url);
    final subscriber = await redis.subscriber();
    return Infrastructure(
      store: RedisKeyValueStore(redis, prefix: config.keyPrefix),
      bus: RedisMessageBus(redis, subscriber, prefix: config.keyPrefix),
      redis: redis,
    );
  }

  final KeyValueStore store;
  final MessageBus bus;

  /// The Redis connection, `null` when in memory.
  final RedisConnection? redis;

  bool get usesRedis => redis != null;

  final _closers = <Future<void> Function()>[];

  /// Runs [closer] (newest first) when [close] is called.
  void onClose(Future<void> Function() closer) => _closers.add(closer);

  Future<void> close() async {
    for (final closer in _closers.reversed) {
      await closer();
    }
    _closers.clear();
    await bus.close();
    await redis?.close();
  }
}
