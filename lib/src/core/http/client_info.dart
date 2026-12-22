import 'package:relic/relic.dart';

import '../../entities/session.dart';

extension ClientInfoRequest on Request {
  /// The caller's user agent and IP address, for the sessions list.
  ///
  /// With [trustProxy] the IP comes from the first `X-Forwarded-For` hop
  /// (set it only behind a proxy that writes that header), otherwise from
  /// the TCP connection.
  ClientInfo clientInfo({bool trustProxy = false}) {
    final userAgent = headers['user-agent']?.firstOrNull?.trim();
    return (
      userAgent: (userAgent == null || userAgent.isEmpty)
          ? null
          : userAgent.substring(0, userAgent.length.clamp(0, 512)),
      ipAddress: _ip(trustProxy),
    );
  }

  String? _ip(bool trustProxy) {
    if (trustProxy) {
      final forwarded = headers['x-forwarded-for']
          ?.expand((v) => v.split(','))
          .map((v) => v.trim())
          .firstWhere((v) => v.isNotEmpty, orElse: () => '');
      if (forwarded != null && forwarded.isNotEmpty) {
        return _normalize(forwarded);
      }
    }
    final remote = connectionInfo.remote;
    if (remote == SocketAddress.none) return null;
    return _normalize(remote.address.toString());
  }

  /// `::ffff:1.2.3.4` (IPv4 seen through an IPv6 socket) → `1.2.3.4`;
  /// drops a CIDR suffix if any.
  static String _normalize(String ip) {
    final bare = ip.split('/').first;
    const mapped = '::ffff:';
    return bare.toLowerCase().startsWith(mapped) && bare.contains('.')
        ? bare.substring(mapped.length)
        : bare;
  }
}
