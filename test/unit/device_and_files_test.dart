import 'package:play_with_relic/src/entities/device.dart';
import 'package:play_with_relic/src/services/avatar_storage.dart';
import 'package:play_with_relic/src/services/geo_locator.dart';
import 'package:test/test.dart';

void main() {
  group('DeviceInfo.fromUserAgent', () {
    final cases = <String?, (String, DeviceType)>{
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36': (
        'Chrome on macOS',
        DeviceType.desktop,
      ),
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36 '
          'Edg/131.0.0.0': (
        'Edge on Windows',
        DeviceType.desktop,
      ),
      'Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 '
          'Firefox/133.0': (
        'Firefox on Linux',
        DeviceType.desktop,
      ),
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 '
          'Mobile/15E148 Safari/604.1': (
        'Safari on iOS',
        DeviceType.mobile,
      ),
      'Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 '
          '(KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1': (
        'Safari on iPadOS',
        DeviceType.tablet,
      ),
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36': (
        'Chrome on Android',
        DeviceType.mobile,
      ),
      'Dart/3.13 (dart:io)': ('Dart', DeviceType.unknown),
      null: ('Unknown device', DeviceType.unknown),
    };
    for (final MapEntry(key: ua, value: (label, type)) in cases.entries) {
      test(label, () {
        final d = DeviceInfo.fromUserAgent(ua);
        expect((d.label, d.type), (label, type));
      });
    }
  });

  test('ImageType.sniff reads magic bytes, not names', () {
    expect(
      ImageType.sniff([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      ImageType.png,
    );
    expect(ImageType.sniff([0xFF, 0xD8, 0xFF, 0xDB]), ImageType.jpeg);
    expect(ImageType.sniff('GIF89a'.codeUnits), ImageType.gif);
    expect(
      ImageType.sniff('RIFF\x00\x00\x00\x00WEBPVP8 '.codeUnits),
      ImageType.webp,
    );
    expect(ImageType.sniff('<svg></svg>'.codeUnits), isNull);
    expect(ImageType.sniff(const []), isNull);
  });

  test('isPrivateAddress', () {
    for (final ip in [
      '127.0.0.1',
      '10.1.2.3',
      '172.16.0.1',
      '172.31.255.255',
      '192.168.1.10',
      '169.254.1.1',
      '100.64.0.1',
      '::1',
      'fe80::1',
      'fd00::1',
    ]) {
      expect(isPrivateAddress(ip), isTrue, reason: ip);
    }
    for (final ip in ['8.8.8.8', '172.32.0.1', '2001:db8::1', 'garbage']) {
      expect(isPrivateAddress(ip), isFalse, reason: ip);
    }
  });
}
