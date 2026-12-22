/// Kind of device, from its user agent.
enum DeviceType { desktop, mobile, tablet, unknown }

/// What a `User-Agent` says about a device: "Chrome on macOS".
/// Best effort: user agents are free text and easy to fake, so this is for
/// display only, never for security decisions.
final class DeviceInfo {
  const DeviceInfo({this.browser, this.os, this.type = DeviceType.unknown});

  factory DeviceInfo.fromUserAgent(String? userAgent) {
    final ua = userAgent ?? '';
    if (ua.trim().isEmpty) return const DeviceInfo();
    return DeviceInfo(browser: _browser(ua), os: _os(ua), type: _type(ua));
  }

  final String? browser;
  final String? os;
  final DeviceType type;

  /// "Chrome on macOS", "Safari", "iOS", or "Unknown device".
  String get label => switch ((browser, os)) {
    (final b?, final o?) => '$b on $o',
    (final b?, null) => b,
    (null, final o?) => o,
    (null, null) => 'Unknown device',
  };

  // Order matters: Edge and Opera also say "Chrome", Chrome says "Safari".
  static const _browsers = [
    ('Edg/', 'Edge'),
    ('EdgA/', 'Edge'),
    ('EdgiOS/', 'Edge'),
    ('OPR/', 'Opera'),
    ('SamsungBrowser/', 'Samsung Internet'),
    ('Firefox/', 'Firefox'),
    ('FxiOS/', 'Firefox'),
    ('CriOS/', 'Chrome'),
    ('Chrome/', 'Chrome'),
    ('Chromium/', 'Chromium'),
    ('Safari/', 'Safari'),
    ('Dart/', 'Dart'),
    ('curl/', 'curl'),
    ('PostmanRuntime/', 'Postman'),
  ];

  static String? _browser(String ua) {
    for (final (token, name) in _browsers) {
      if (ua.contains(token)) return name;
    }
    return null;
  }

  static String? _os(String ua) {
    if (ua.contains('iPhone') || ua.contains('iPod')) return 'iOS';
    if (ua.contains('iPad')) return 'iPadOS';
    if (ua.contains('Android')) return 'Android';
    if (ua.contains('CrOS')) return 'ChromeOS';
    if (ua.contains('Windows')) return 'Windows';
    if (ua.contains('Mac OS X') || ua.contains('Macintosh')) return 'macOS';
    if (ua.contains('Linux')) return 'Linux';
    return null;
  }

  static DeviceType _type(String ua) {
    if (ua.contains('iPad') || ua.contains('Tablet')) return DeviceType.tablet;
    if (ua.contains('Android') && !ua.contains('Mobile')) {
      return DeviceType.tablet;
    }
    if (ua.contains('Mobi') ||
        ua.contains('iPhone') ||
        ua.contains('Android')) {
      return DeviceType.mobile;
    }
    if (_os(ua) != null) return DeviceType.desktop;
    return DeviceType.unknown;
  }
}
