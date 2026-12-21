import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

import '../../entities/role.dart';
import '../../entities/account.dart';
import '../exceptions/app_exception.dart';

/// Who is calling: decoded from a valid access token. [id] is a row id in
/// `admins` when [role] is [Role.admin], otherwise in `users`.
typedef AuthClaims = ({int id, String email, Role role});

/// A freshly signed access token.
typedef IssuedToken = ({String token, Duration expiresIn});

/// Issues and verifies access tokens. Services depend on this interface.
abstract interface class TokenService {
  IssuedToken issue(Account account);

  /// Throws [UnauthorizedException] if the token is invalid or expired.
  AuthClaims verify(String token);
}

/// HS256-signed JWTs: `sub` = account id, plus `email` and `role` claims
/// (`role` says which table `sub` points into).
class JwtTokenService implements TokenService {
  JwtTokenService({required String secret, required this.ttl})
    : _key = SecretKey(secret);

  static const _issuer = 'play_with_relic';

  final SecretKey _key;
  final Duration ttl;

  @override
  IssuedToken issue(Account account) {
    final token = JWT(
      {'email': account.email, 'role': account.role.name},
      subject: '${account.id}',
      issuer: _issuer,
    ).sign(_key, expiresIn: ttl);
    return (token: token, expiresIn: ttl);
  }

  @override
  AuthClaims verify(String token) {
    try {
      final jwt = JWT.verify(token, _key, issuer: _issuer);
      final payload = jwt.payload as Map<String, dynamic>;
      return (
        id: int.parse(jwt.subject!),
        email: payload['email'] as String,
        role: Role.parse(payload['role'] as String),
      );
    } on JWTExpiredException {
      throw const UnauthorizedException('Token expired');
    } catch (_) {
      throw const UnauthorizedException('Invalid token');
    }
  }
}
