/// Turns an IP address into a place people recognize ("Paris, France").
/// Implemented outside the services (it may call a network service).
abstract interface class GeoLocator {
  /// The place of [ipAddress], or `null` when unknown. Never throws.
  Future<String?> locate(String ipAddress);
}

/// Label for loopback and private addresses (dev machines, office LANs).
const localNetworkLabel = 'Local network';

/// Knows only private networks; everything else is unknown (tests, or
/// lookups switched off with `GEOIP_LOOKUP=false`).
class LocalOnlyGeoLocator implements GeoLocator {
  const LocalOnlyGeoLocator();

  @override
  Future<String?> locate(String ipAddress) async =>
      isPrivateAddress(ipAddress) ? localNetworkLabel : null;
}

/// Loopback, private (RFC 1918 / ULA), link-local and CGNAT addresses: no
/// public location exists for them.
bool isPrivateAddress(String ip) {
  final v = ip.toLowerCase();
  if (v == '::1' || v == '::' || v.startsWith('fe80:')) return true;
  if (v.startsWith('fc') || v.startsWith('fd')) return true;
  final parts = v.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.contains(null)) return false;
  final [a!, b!, _, _] = parts;
  return a == 10 ||
      a == 127 ||
      a == 0 ||
      (a == 172 && b >= 16 && b <= 31) ||
      (a == 192 && b == 168) ||
      (a == 169 && b == 254) ||
      (a == 100 && b >= 64 && b <= 127);
}
