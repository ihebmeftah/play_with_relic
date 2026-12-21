import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:test/test.dart';

void main() {
  test('fromMap uses defaults for missing keys', () {
    final c = AppConfig.fromMap({});
    expect(c.port, 8080);
    expect(c.auth.tokenTtl, const Duration(minutes: 60));
    expect(c.auth.bcryptCost, 10);
    expect(c.auth.adminEmail, isNull);
    expect(c.logRequests, isTrue);
  });

  test('fromMap parses values', () {
    final c = AppConfig.fromMap({
      'HOST': '0.0.0.0',
      'PORT': '9000',
      'JWT_SECRET': 'x' * 32,
      'JWT_TTL_MINUTES': '15',
      'BCRYPT_COST': '12',
      'ADMIN_EMAIL': 'root@x.io',
      'ADMIN_PASSWORD': 'pw',
      'LOG_REQUESTS': 'false',
    });
    expect(c.host, '0.0.0.0');
    expect(c.port, 9000);
    expect(c.auth.jwtSecret, 'x' * 32);
    expect(c.auth.tokenTtl, const Duration(minutes: 15));
    expect(c.auth.bcryptCost, 12);
    expect(c.auth.adminEmail, 'root@x.io');
    expect(c.auth.adminPassword, 'pw');
    expect(c.logRequests, isFalse);
  });

  test('invalid values fail fast', () {
    expect(() => AppConfig.fromMap({'PORT': 'abc'}), throwsFormatException);
    expect(
      () => AppConfig.fromMap({'LOG_REQUESTS': 'maybe'}),
      throwsFormatException,
    );
    expect(
      () => AppConfig.fromMap({'JWT_SECRET': 'too-short'}),
      throwsFormatException,
    );
  });

  test('load reads a .env file', () {
    final dir = Directory.systemTemp.createTempSync('cfg');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/.env')
      ..writeAsStringSync('ADMIN_NAME=from-file\nCORS_ORIGIN=https://x.dev\n');

    final c = AppConfig.load(envFile: file.path);
    expect(c.auth.adminName, Platform.environment['ADMIN_NAME'] ?? 'from-file');
    expect(
      c.corsOrigin,
      Platform.environment['CORS_ORIGIN'] ?? 'https://x.dev',
    );
  });

  test('load tolerates a missing .env file', () {
    expect(() => AppConfig.load(envFile: '/nonexistent/.env'), returnsNormally);
  });
}
