import 'package:relic/relic.dart';

import '../core/cache/rate_limiter.dart';
import '../core/http/client_info.dart';

/// Allows [rule] requests per client IP (per [name], e.g. `login`), then
/// answers 429 with `Retry-After`. Counters live in the shared store, so
/// the limit holds across servers. Requests without a known IP pass.
Middleware rateLimit(
  RateLimiter limiter, {
  required String name,
  required RateLimit rule,
  bool trustProxy = false,
}) =>
    (Handler next) => (Request req) async {
      final ip = req.clientInfo(trustProxy: trustProxy).ipAddress;
      if (ip != null) await limiter.hit('$name:ip:$ip', rule);
      return next(req);
    };
