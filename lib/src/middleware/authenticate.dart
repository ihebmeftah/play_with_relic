import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/security/token_service.dart';
import '../entities/account.dart';

/// Request-scoped claims. ContextProperty must be a top-level global.
final _authProperty = ContextProperty<AuthClaims>('auth');
final _accountProperty = ContextProperty<Account>('account');

extension RequestAuthX on Request {
  /// The caller's verified claims. Only available behind [authenticate].
  AuthClaims get auth => _authProperty.get(this);

  /// The caller's account as loaded for this request (permissions,
  /// workspace). Only behind [authenticate] given an `ensureActive`.
  Account get account =>
      _accountProperty[this] ??
      (throw StateError('No account: authenticate() without ensureActive'));
}

/// Requires `Authorization: Bearer <token>`; verifies it with [tokens] and
/// stores the claims on the request (`req.auth`). Otherwise 401.
///
/// [ensureActive], when given, runs next (e.g. `AuthService.ensureActive`):
/// it throws 401 for an account deleted or deactivated after its token was
/// issued (or whose session ended), and returns the account, kept on the
/// request as `req.account`.
Middleware authenticate(
  TokenService tokens, {
  Future<Account> Function(AuthClaims claims)? ensureActive,
}) {
  return (Handler next) {
    return (Request req) async {
      final header = req.headers['authorization']?.firstOrNull ?? '';
      const scheme = 'bearer ';
      if (!header.toLowerCase().startsWith(scheme)) {
        throw const UnauthorizedException('Missing bearer token');
      }
      final claims = tokens.verify(header.substring(scheme.length).trim());
      if (ensureActive != null) {
        _accountProperty[req] = await ensureActive(claims);
      }
      _authProperty[req] = claims;
      return next(req);
    };
  };
}
