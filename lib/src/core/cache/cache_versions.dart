import 'key_value_store.dart';

/// Version counters (`ver:<scope>`) that make cached data stale at once:
/// a cache key includes the scope's [current] version, and every write
/// to the scope calls [bump].
class CacheVersions {
  const CacheVersions(this._store);

  final KeyValueStore _store;

  Future<String> current(String scope) async =>
      await _store.get('ver:$scope') ?? '0';

  Future<void> bump(String scope) async {
    await _store.increment('ver:$scope');
  }

  /// The scope of everything a dashboard shows for workspace [adminId].
  static String workspace(int adminId) => 'ws:$adminId';
}
