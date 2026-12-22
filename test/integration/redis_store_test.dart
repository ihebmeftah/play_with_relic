import 'package:play_with_relic/play_with_relic.dart';
import 'package:play_with_relic/src/core/cache/redis_key_value_store.dart';
import 'package:test/test.dart';

/// [RedisKeyValueStore] against the real Redis test database.
void main() {
  late RedisConnection redis;

  setUpAll(() async {
    final config =
        (AppConfig.load().redis.url == null
                ? const RedisConfig(url: RedisUrl(host: 'localhost'))
                : AppConfig.load().redis)
            .forTests();
    try {
      redis = await RedisConnection.open(config.url!);
    } catch (_) {
      fail('Redis unreachable at ${config.url}. Run `make db-up` first.');
    }
  });
  setUp(() => redis.flushDatabase());
  tearDownAll(() => redis.close());

  test('get/set/delete with expiry, prefixed', () async {
    final store = RedisKeyValueStore(redis, prefix: 'one');
    final other = RedisKeyValueStore(redis, prefix: 'two');
    await store.set('k', 'v', ttl: const Duration(seconds: 30));
    expect(await store.get('k'), 'v');
    expect(await other.get('k'), isNull);
    final ttl = await store.timeToLive('k');
    expect(ttl!.inSeconds, inInclusiveRange(28, 30));
    await store.set('forever', 'x');
    expect(await store.timeToLive('forever'), isNull);
    await store.delete(['k', 'forever']);
    expect(await store.get('k'), isNull);
    expect(await store.get('missing'), isNull);
  });

  test('increment sets the expiry once, atomically', () async {
    final store = RedisKeyValueStore(redis);
    expect(await store.increment('n', ttl: const Duration(seconds: 1)), 1);
    expect(await store.increment('n', ttl: const Duration(hours: 1)), 2);
    expect(
      (await store.timeToLive('n'))!.inMilliseconds,
      lessThanOrEqualTo(1000),
    );
    final counts = await Future.wait([
      for (var i = 0; i < 20; i++) store.increment('c'),
    ]);
    expect(counts.toSet().length, 20);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(await store.get('n'), isNull);
  });
}
