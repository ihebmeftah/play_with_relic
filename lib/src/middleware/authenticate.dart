import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/security/token_service.dart';

/// Request-scoped claims. ContextProperty must be a top-level global.
final _authProperty = ContextProperty<AuthClaims>('auth');

extension RequestAuthX on Request {
  /// The caller's verified claims. Only available behind [authenticate].
  AuthClaims get auth => _authProperty.get(this);
}

/// Requires `Authorization: Bearer <token>`; verifies it with [tokens] and
/// stores the claims on the request (`req.auth`). Otherwise 401.
Middleware authenticate(TokenService tokens) {
  return (Handler next) {
    return (Request req) {
      final header = req.headers['authorization']?.firstOrNull ?? '';
      const scheme = 'bearer ';
      if (!header.toLowerCase().startsWith(scheme)) {
        throw const UnauthorizedException('Missing bearer token');
      }
      _authProperty[req] = tokens.verify(
        header.substring(scheme.length).trim(),
      );
      return next(req);
    };
  };
}
