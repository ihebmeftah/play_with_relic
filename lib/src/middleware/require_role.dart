import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../entities/role.dart';
import 'authenticate.dart';

/// Methods that change data.
const writeMethods = {Method.post, Method.put, Method.patch, Method.delete};

/// Requires the caller to have [role] (403 otherwise). With [only], the
/// check applies to those methods only (e.g. `only: writeMethods`).
///
/// Must run *after* [authenticate] (register it later / deeper).
Middleware requireRole(Role role, {Set<Method>? only}) {
  return (Handler next) {
    return (Request req) {
      if ((only == null || only.contains(req.method)) &&
          req.auth.role != role) {
        throw ForbiddenException('Requires the ${role.name} role');
      }
      return next(req);
    };
  };
}
