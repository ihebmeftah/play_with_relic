import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/security/password_hasher.dart';
import 'package:play_with_relic/src/core/security/token_service.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/admin.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:test/test.dart';

void main() {
  const secret = 'test-secret-test-secret-test-secret!';
  final tokens = JwtTokenService(secret: secret, ttl: const Duration(hours: 1));
  final admin = AdminAccount(
    Admin(id: 7, name: 'Root', email: 'root@x.io', createdAt: DateTime(2026)),
  );

  Matcher unauthorized(String message) => throwsA(
    isA<UnauthorizedException>().having((e) => e.message, 'message', message),
  );

  test('issue → verify round-trips the claims', () {
    final claims = tokens.verify(tokens.issue(admin, sessionId: 3).token);
    expect(claims, (id: 7, email: 'root@x.io', role: Role.admin, sessionId: 3));
  });

  test('rejects a token signed with another secret', () {
    final other = JwtTokenService(
      secret: 'another-secret-another-secret-12345',
      ttl: const Duration(hours: 1),
    );
    expect(
      () => tokens.verify(other.issue(admin, sessionId: 1).token),
      unauthorized('Invalid token'),
    );
  });

  test('rejects garbage and tampered tokens', () {
    expect(() => tokens.verify('not-a-jwt'), unauthorized('Invalid token'));
    final token = tokens.issue(admin, sessionId: 1).token;
    final tampered = '${token.substring(0, token.length - 2)}xx';
    expect(() => tokens.verify(tampered), unauthorized('Invalid token'));
  });

  test('rejects an expired token', () {
    final expired = JWT(
      {'email': 'root@x.io', 'role': 'admin'},
      subject: '7',
      issuer: 'play_with_relic',
    ).sign(SecretKey(secret), expiresIn: const Duration(seconds: -1));
    expect(() => tokens.verify(expired), unauthorized('Token expired'));
  });

  group('BcryptPasswordHasher', () {
    const hasher = BcryptPasswordHasher(cost: 4); // low cost: fast tests

    test('hashes with a salt and verifies', () {
      final a = hasher.hash('secret123');
      final b = hasher.hash('secret123');
      expect(a, isNot('secret123'));
      expect(a, isNot(b)); // random salt
      expect(hasher.verify('secret123', a), isTrue);
      expect(hasher.verify('wrong', a), isFalse);
    });

    test('a malformed hash (migration placeholder) never matches', () {
      expect(hasher.verify('anything', '!'), isFalse);
    });
  });
}
