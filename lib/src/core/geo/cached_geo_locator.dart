import '../../services/geo_locator.dart';
import '../cache/key_value_store.dart';

/// [GeoLocator] that remembers each IP's place for [ttl] in the shared
/// store (`geo:<ip>`), so every server and restart reuses the lookups.
/// Unknown places are cached too (as an empty string), for less time.
class CachedGeoLocator implements GeoLocator {
  CachedGeoLocator(
    this._inner,
    this._store, {
    this.ttl = const Duration(days: 1),
    this.unknownTtl = const Duration(hours: 1),
  });

  final GeoLocator _inner;
  final KeyValueStore _store;
  final Duration ttl;
  final Duration unknownTtl;

  @override
  Future<String?> locate(String ipAddress) async {
    final key = 'geo:$ipAddress';
    final cached = await _store.get(key);
    if (cached != null) return cached.isEmpty ? null : cached;
    final place = await _inner.locate(ipAddress);
    await _store.set(key, place ?? '', ttl: place == null ? unknownTtl : ttl);
    return place;
  }
}
