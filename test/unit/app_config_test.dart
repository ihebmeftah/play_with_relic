import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:test/test.dart';

void main() {
  test('fromMap uses defaults for missing keys', () {
    final c = AppConfig.fromMap({});
    expect(c.port, 8080);
    expect(c.apiKey, 'dev-secret');
    expect(c.logRequests, isTrue);
  });

  test('fromMap parses values', () {
    final c = AppConfig.fromMap({
      'HOST': '0.0.0.0',
      'PORT': '9000',
      'API_KEY': 'k',
      'LOG_REQUESTS': 'false',
    });
    expect(c.host, '0.0.0.0');
    expect(c.port, 9000);
    expect(c.apiKey, 'k');
    expect(c.logRequests, isFalse);
  });

  test('invalid values fail fast', () {
    expect(() => AppConfig.fromMap({'PORT': 'abc'}), throwsFormatException);
    expect(
      () => AppConfig.fromMap({'LOG_REQUESTS': 'maybe'}),
      throwsFormatException,
    );
  });

  test('load reads a .env file', () {
    final dir = Directory.systemTemp.createTempSync('cfg');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/.env')
      ..writeAsStringSync('API_KEY=from-file\nCORS_ORIGIN=https://x.dev\n');

    final c = AppConfig.load(envFile: file.path);
    expect(c.apiKey, Platform.environment['API_KEY'] ?? 'from-file');
    expect(
      c.corsOrigin,
      Platform.environment['CORS_ORIGIN'] ?? 'https://x.dev',
    );
  });

  test('load tolerates a missing .env file', () {
    expect(() => AppConfig.load(envFile: '/nonexistent/.env'), returnsNormally);
  });
}
