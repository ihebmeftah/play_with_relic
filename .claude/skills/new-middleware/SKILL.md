---
name: new-middleware
description: Create a Relic middleware in this project (auth, rate limiting, timing, headers, request context, etc.) and register it globally or per route group. Use when the user asks to add middleware, a filter, an interceptor, or cross-cutting request/response behavior.
---

# New middleware

Relic: `typedef Middleware = Handler Function(Handler next);` and `typedef Handler = FutureOr<Result> Function(Request req);`

## Template — `lib/src/middleware/<name>.dart`
```dart
import 'package:relic/relic.dart';

/// One-line description of what it does.
Middleware myMiddleware({/* options */}) {
  return (Handler next) {
    return (Request req) async {
      // before: inspect req; short-circuit by returning a Response
      //         or by throwing an AppException (errorHandler renders it)
      final result = await next(req);
      if (result is! Response) return result; // WebSocketUpgrade / Hijack
      // after: modify the response
      return result.copyWith(
        headers: result.headers.transform((h) => h['x-foo'] = ['bar']),
      );
    };
  };
}
```

## Passing data to handlers
Declare a **top-level** `final _prop = ContextProperty<T>('name');`, set it with `_prop[req] = value;`, expose it via an extension getter on `Request` (see `request_id.dart`). Never create a ContextProperty per request.

## Registering
- **Global** (runs for every request incl. 404/405): add `..use('/', myMiddleware())` on the outer app in `lib/src/app.dart`. Order matters: first registered on the same path is outermost. Keep `errorHandler()` last (innermost) so the others see its JSON responses.
- **Route group only**: `group.use('/', myMiddleware())` inside the resource's `XxxRoutes.injectIn`, or `router.use('/api/v1/xxxs', ...)` in `api_routes.dart`. Relic skips `use` middleware for unmatched routes.

## Done when
An integration test in `test/integration/` asserts the behavior, and `dart analyze` + `dart test` are clean.
