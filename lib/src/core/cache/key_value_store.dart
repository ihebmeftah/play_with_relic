/// A shared key/value store with expiry: Redis in production
/// ([RedisKeyValueStore]), [MemoryKeyValueStore] without it and in tests.
///
/// Keys are plain strings (callers namespace them, e.g. `auth:session:3`);
/// the Redis store adds the app's `REDIS_PREFIX`. Values are strings (JSON
/// for structured data). Pure Dart: services may depend on it.
abstract interface class KeyValueStore {
  Future<String?> get(String key);

  /// Stores [value]; it disappears after [ttl] (never without one).
  Future<void> set(String key, String value, {Duration? ttl});

  /// Atomically adds 1 to the counter at [key] (missing = 0) and returns
  /// the new value. A counter created by this call expires after [ttl].
  Future<int> increment(String key, {Duration? ttl});

  /// Time left before [key] expires; `null` if it doesn't exist or never
  /// expires.
  Future<Duration?> timeToLive(String key);

  Future<void> delete(Iterable<String> keys);
}

/// In-process [KeyValueStore]. Expired entries are dropped when read.
/// [now] is injectable for tests.
class MemoryKeyValueStore implements KeyValueStore {
  MemoryKeyValueStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final _entries = <String, ({String value, DateTime? expiresAt})>{};

  /// Live keys (tests).
  Iterable<String> get keys {
    _purge();
    return _entries.keys;
  }

  @override
  Future<String?> get(String key) async => _live(key)?.value;

  @override
  Future<void> set(String key, String value, {Duration? ttl}) async {
    _entries[key] = (value: value, expiresAt: _expiry(ttl));
  }

  @override
  Future<int> increment(String key, {Duration? ttl}) async {
    final entry = _live(key);
    final next = (int.tryParse(entry?.value ?? '') ?? 0) + 1;
    _entries[key] = (
      value: '$next',
      expiresAt: entry == null ? _expiry(ttl) : entry.expiresAt,
    );
    return next;
  }

  @override
  Future<Duration?> timeToLive(String key) async {
    final expiresAt = _live(key)?.expiresAt;
    return expiresAt?.difference(_now());
  }

  @override
  Future<void> delete(Iterable<String> keys) async {
    for (final k in keys) {
      _entries.remove(k);
    }
  }

  DateTime? _expiry(Duration? ttl) => ttl == null ? null : _now().add(ttl);

  ({String value, DateTime? expiresAt})? _live(String key) {
    final entry = _entries[key];
    if (entry == null) return null;
    final expiresAt = entry.expiresAt;
    if (expiresAt != null && !_now().isBefore(expiresAt)) {
      _entries.remove(key);
      return null;
    }
    return entry;
  }

  void _purge() {
    final now = _now();
    _entries.removeWhere(
      (_, e) => e.expiresAt != null && !now.isBefore(e.expiresAt!),
    );
  }
}
