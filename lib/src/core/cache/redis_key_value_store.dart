import 'dart:io';

import 'package:dart_valkey/dart_valkey.dart';

import '../redis/redis_connection.dart';
import 'key_value_store.dart';

/// [KeyValueStore] on Redis. Every key gets [prefix] (`pwr:`).
///
/// Fails soft: with Redis unreachable, reads miss (`null`), writes are
/// dropped and [increment] answers 0, so callers fall back to the database
/// and rate limits let requests through instead of failing them. Errors
/// are logged at most once a minute.
class RedisKeyValueStore implements KeyValueStore {
  RedisKeyValueStore(this._redis, {String prefix = 'pwr'})
    : _prefix = prefix.endsWith(':') ? prefix : '$prefix:';

  final RedisConnection _redis;
  final String _prefix;
  DateTime? _lastWarning;

  /// INCR, then set the expiry only when the key was just created, in one
  /// atomic step (a crash between two commands would leave a counter that
  /// never expires).
  static const _incrementScript = '''
local v = redis.call('INCR', KEYS[1])
if v == 1 and tonumber(ARGV[1]) > 0 then
  redis.call('PEXPIRE', KEYS[1], ARGV[1])
end
return v''';

  String _key(String key) => '$_prefix$key';

  @override
  Future<String?> get(String key) =>
      _soft(null, () => _redis.run((c) => c.get(_key(key))));

  @override
  Future<void> set(String key, String value, {Duration? ttl}) => _soft(
    null,
    () => _redis.run(
      (c) => c.set(
        _key(key),
        value,
        expire: ttl == null
            ? null
            : ExpireDuration(ttl, type: ExpireDurationTypes.PX),
      ),
    ),
  );

  @override
  Future<int> increment(String key, {Duration? ttl}) => _soft(
    0,
    () async => _int(
      await _redis.run(
        (c) => c.execute(
          EvalCommand(
            script: _incrementScript,
            numberOfKeys: 1,
            keys: [_key(key)],
            args: ['${ttl?.inMilliseconds ?? 0}'],
          ),
        ),
      ),
    ),
  );

  @override
  Future<Duration?> timeToLive(String key) => _soft(null, () async {
    final ms = _int(
      await _redis.run(
        (c) => c.execute(
          EvalCommand(
            script: "return redis.call('PTTL', KEYS[1])",
            numberOfKeys: 1,
            keys: [_key(key)],
          ),
        ),
      ),
    );
    return ms < 0 ? null : Duration(milliseconds: ms);
  });

  @override
  Future<void> delete(Iterable<String> keys) async {
    final all = [for (final k in keys) _key(k)];
    if (all.isEmpty) return;
    await _soft(null, () => _redis.run((c) => c.del(all)));
  }

  static int _int(Object? value) => switch (value) {
    final int v => v,
    final Object v => int.parse('$v'),
    null => throw StateError('Redis returned nothing'),
  };

  Future<T> _soft<T>(T fallback, Future<Object?> Function() call) async {
    try {
      final result = await call();
      return result is T ? result : fallback;
    } catch (e) {
      final now = DateTime.now();
      final last = _lastWarning;
      if (last == null || now.difference(last) > const Duration(minutes: 1)) {
        _lastWarning = now;
        stderr.writeln('⚠️  Redis unavailable, using the database only: $e');
      }
      return fallback;
    }
  }
}
