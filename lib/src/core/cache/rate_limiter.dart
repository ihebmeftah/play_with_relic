import '../exceptions/app_exception.dart';
import 'key_value_store.dart';

/// A limit: at most [limit] hits per [window] (fixed window, starting at
/// the first hit).
typedef RateLimit = ({int limit, Duration window});

/// Fixed-window counters in a [KeyValueStore] (`rl:<bucket>`), shared by
/// every server when the store is Redis.
class RateLimiter {
  const RateLimiter(this._store);

  final KeyValueStore _store;

  /// Counts one hit on [bucket]; throws [TooManyRequestsException] (with
  /// the time left in the window) once [rule] is exceeded.
  Future<void> hit(String bucket, RateLimit rule) async {
    final key = 'rl:$bucket';
    final count = await _store.increment(key, ttl: rule.window);
    if (count > rule.limit) {
      throw TooManyRequestsException(
        await _store.timeToLive(key) ?? rule.window,
      );
    }
  }

  /// Throws if [bucket] is already over [rule], without counting a hit.
  Future<void> check(String bucket, RateLimit rule) async {
    final key = 'rl:$bucket';
    final count = int.tryParse(await _store.get(key) ?? '') ?? 0;
    if (count >= rule.limit) {
      throw TooManyRequestsException(
        await _store.timeToLive(key) ?? rule.window,
      );
    }
  }

  Future<void> reset(String bucket) => _store.delete(['rl:$bucket']);
}
