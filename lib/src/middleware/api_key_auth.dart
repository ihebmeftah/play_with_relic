import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';

/// Requires a matching `x-api-key` header.
///
/// Requests whose method is in [publicMethods] pass through without a key,
/// so reads are public and writes are protected by default.
Middleware apiKeyAuth(
  String apiKey, {
  Set<Method> publicMethods = const {Method.get, Method.head, Method.options},
}) {
  return (Handler next) {
    return (Request req) {
      if (publicMethods.contains(req.method)) return next(req);

      final provided = req.headers['x-api-key'];
      if (provided == null || provided.isEmpty || provided.first != apiKey) {
        throw const UnauthorizedException(
          'Missing or invalid x-api-key header',
        );
      }
      return next(req);
    };
  };
}
