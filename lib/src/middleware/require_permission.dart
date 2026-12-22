import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../entities/account.dart';
import '../entities/permission.dart';
import 'authenticate.dart';

/// Requires, per HTTP method, **one of** the listed permissions (403
/// otherwise). Admins pass every check; methods not in [anyOf] are open to
/// any signed-in account (services still scope what they see).
///
/// Must run after [authenticate] given an `ensureActive` (it reads
/// `req.account`).
Middleware requirePermissions(Map<Method, Set<Permission>> anyOf) {
  return (Handler next) {
    return (Request req) {
      final needed = anyOf[req.method];
      if (needed != null && !needed.any(req.account.can)) {
        throw ForbiddenException(
          'Requires one of: ${needed.map((p) => p.key).join(', ')}',
        );
      }
      return next(req);
    };
  };
}

/// [requirePermissions] for every method.
Middleware requirePermission(Permission permission) => requirePermissions({
  for (final m in Method.values) m: {permission},
});

/// Who is calling, as the resource controllers need it. Behind
/// [authenticate] given an `ensureActive`.
extension CallerRequest on Request {
  /// The workspace (owning admin) the caller works in.
  int get orgId => account.orgId;

  /// The caller's user id when they lack [viewAll] (so services narrow
  /// what they see to their own), `null` when they may see everything.
  int? visibleTo(Permission viewAll) =>
      account.can(viewAll) ? null : account.id;

  /// The caller's id when they are a user acting on the admin's behalf,
  /// `null` for the admin.
  int? get actingUserId => account is AdminAccount ? null : account.id;
}
