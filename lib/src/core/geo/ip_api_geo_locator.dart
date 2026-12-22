import 'dart:convert';
import 'dart:io';

import '../../services/geo_locator.dart';

/// Looks public IPs up with the free ip-api.com service ("City, Country").
/// Private addresses never leave the server. Results are cached in memory
/// (bounded), and any failure just means "unknown location".
///
/// Privacy: this sends the client's IP address to a third party. Switch it
/// off with `GEOIP_LOOKUP=false`.
class IpApiGeoLocator implements GeoLocator {
  IpApiGeoLocator({
    HttpClient? client,
    this.timeout = const Duration(seconds: 2),
    this.cacheSize = 1000,
  }) : _client = client ?? HttpClient();

  final HttpClient _client;
  final Duration timeout;
  final int cacheSize;
  final _cache = <String, String?>{};

  @override
  Future<String?> locate(String ipAddress) async {
    if (isPrivateAddress(ipAddress)) return localNetworkLabel;
    if (_cache.containsKey(ipAddress)) return _cache[ipAddress];
    final location = await _lookup(ipAddress);
    if (_cache.length >= cacheSize) _cache.remove(_cache.keys.first);
    _cache[ipAddress] = location;
    return location;
  }

  Future<String?> _lookup(String ip) async {
    try {
      final uri = Uri.http('ip-api.com', '/json/${Uri.encodeComponent(ip)}', {
        'fields': 'status,country,regionName,city',
      });
      final request = await _client.getUrl(uri).timeout(timeout);
      final response = await request.close().timeout(timeout);
      if (response.statusCode != 200) return null;
      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['status'] != 'success') return null;
      final parts = [
        json['city'] ?? json['regionName'],
        json['country'],
      ].whereType<String>().where((p) => p.isNotEmpty);
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }
}
