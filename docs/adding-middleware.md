# Adding middleware, step by step

Middleware is code that runs **around** your handlers: before the request reaches the controller, after the response comes back, or both. Use it for anything cross-cutting: headers, timing, rate limiting, content checks, request context, logging, auth.

This guide uses five real examples besides auth. All the code was compiled and tested in a dry run (`dart analyze` clean, all tests pass).

| Example | File | Kind | Registered |
| --- | --- | --- | --- |
| Response time header | `middleware/response_time.dart` | after | global |
| Security headers | `middleware/security_headers.dart` | after, configurable | global |
| Require JSON (415) | `middleware/require_json.dart` | before, short-circuit | one route group |
| Rate limit (429) | `middleware/rate_limit.dart` | before, with state | one single route |
| Locale (`req.locale`) | `middleware/locale.dart` | passes data to handlers | global |

Already in the project: `request_logger.dart` (pretty access log, a complete real-world example of an after middleware), `authenticate.dart` (Bearer JWT → `req.auth`, a context middleware), `require_role.dart` (403, a before middleware), `request_id.dart`, `cors.dart`, `error_handler.dart`.

---

## 1. What a middleware is

```dart
typedef Handler = FutureOr<Result> Function(Request req);
typedef Middleware = Handler Function(Handler next);
```

A middleware takes the **next** handler and returns a new handler that wraps it. In this project each middleware is a **factory function** (so it can take options) in `lib/src/middleware/<name>.dart`:

```dart
import 'package:relic/relic.dart';

Middleware myMiddleware({/* options */}) {
  return (Handler next) {
    return (Request req) async {
      // BEFORE: inspect req. To stop here, throw an AppException
      //         (errorHandler renders it) or return a Response.
      final result = await next(req); // call the rest of the pipeline
      if (result is! Response) return result; // WebSocket upgrade / hijack
      // AFTER: change the response (headers, ...)
      return result.copyWith(
        headers: result.headers.transform((h) => h['x-foo'] = ['bar']),
      );
    };
  };
}
```

There are three shapes:

- **Before**: check something, then call `next(req)` or stop (examples 3 and 4).
- **After**: call `next(req)` first, then modify the response (examples 1 and 2).
- **Context**: compute a value, attach it to the request, call `next(req)` (example 5).

## 2. Where to register it

There are three places, from widest to narrowest scope.

**a) Global: every request, including 404/405.** In `lib/src/app.dart`, on the outer app:

```dart
  // Order: first `use` registered on the same path is outermost.
  final app = RelicApp();
  if (config.logRequests) app.use('/', requestLogger());
  app
    ..use('/', responseTime())
    ..use('/', requestId())
    ..use('/', securityHeaders())
    ..use('/', cors(origin: config.corsOrigin))
    ..use('/', locale())
    ..use('/', errorHandler())
    ..any('/**', router.asHandler);
```

**b) One route group: every route of one resource.** In the resource's `XxxRoutes.injectIn`:

```dart
  @override
  void injectIn(RelicRouter router) {
    final products = router.group('/products')
      ..get('/', _controller.index)
      ..post(
        '/',
        writeLimit == null ? _controller.store : writeLimit!(_controller.store),
      )
      ..get('/:id', _controller.show)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    // Same path: first registered = outermost → auth runs before requireJson.
    for (final m in middleware) {
      products.use('/', m);
    }
    products.use('/', requireJson());
  }
}
```

**c) One single route.** A middleware is just `Handler Function(Handler)`, so call it on the controller method:

```dart
router.post('/', rateLimit(maxRequests: 30)(_controller.store));
```

### Order rules

- On the same path, the **first registered is the outermost**: it runs first before the handler and last after it.
- Global (`app.dart`) wraps group middleware, which wraps single-route middleware.
- Keep `errorHandler()` registered **last** in `app.dart` (innermost), so every other middleware sees a proper JSON response even when a handler throws.
- Group and route middleware (`group.use(...)`) only runs for **matched** routes. To run on 404/405 too, register it globally.

Request flow with the setup in this guide:

```text
request → requestLogger → responseTime → requestId → securityHeaders → cors → locale → errorHandler
        → [router] → authenticate → requireRole (writes) → requireJson → rateLimit (POST only) → controller
```

---

## 3. Example 1: response time (after, global)

### `lib/src/middleware/response_time.dart`

```dart
import 'package:relic/relic.dart';

/// Measures how long the rest of the pipeline took and adds it as an
/// `x-response-time` header (e.g. `x-response-time: 3ms`).
///
/// Example of an **after** middleware: it lets the request through first,
/// then modifies the response.
Middleware responseTime() {
  return (Handler next) {
    return (Request req) async {
      final watch = Stopwatch()..start();
      final result = await next(req);
      if (result is! Response) return result; // WebSocket upgrade / hijack
      final ms = watch.elapsedMilliseconds;
      return result.copyWith(
        headers: result.headers.transform(
          (h) => h['x-response-time'] = ['${ms}ms'],
        ),
      );
    };
  };
}
```

Register it **first** in `app.dart` so it measures everything: `..use('/', responseTime())`.

## 4. Example 2: security headers (after, configurable)

### `lib/src/middleware/security_headers.dart`

```dart
import 'package:relic/relic.dart';

/// Adds common security headers to every response.
///
/// Example of a **configurable** middleware: options are factory parameters.
Middleware securityHeaders({bool noStore = true}) {
  return (Handler next) {
    return (Request req) async {
      final result = await next(req);
      if (result is! Response) return result;
      return result.copyWith(
        headers: result.headers.transform((h) {
          h['x-content-type-options'] = ['nosniff'];
          h['x-frame-options'] = ['DENY'];
          h['referrer-policy'] = ['no-referrer'];
          if (noStore) h['cache-control'] = ['no-store'];
        }),
      );
    };
  };
}
```

Register: `..use('/', securityHeaders())`, or `securityHeaders(noStore: false)` to allow caching.

## 5. Example 3: require JSON (before, short-circuit, one group)

### `lib/src/middleware/require_json.dart`

```dart
import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';

/// Rejects POST/PUT/PATCH requests whose `content-type` is not JSON with
/// `415 Unsupported Media Type`.
///
/// Example of a **before** middleware that short-circuits: it throws an
/// [AppException] and never calls `next`; `errorHandler()` renders the JSON.
Middleware requireJson() {
  const methodsWithBody = {Method.post, Method.put, Method.patch};
  return (Handler next) {
    return (Request req) {
      if (methodsWithBody.contains(req.method)) {
        final type = req.headers['content-type']?.firstOrNull ?? '';
        if (!type.toLowerCase().startsWith('application/json')) {
          throw const AppException(
            415,
            'Content-Type must be application/json',
          );
        }
      }
      return next(req);
    };
  };
}
```

To stop a request, **throw an `AppException`** with any status: `const AppException(415, '...')`. You can also add a dedicated subclass in `core/exceptions/app_exception.dart`. `errorHandler()` turns it into `{"error": {"status": 415, "message": ...}}`.

Register on the group in `product_routes.dart`, **after** the auth middleware list, so a missing token gives 401 before 415 (see section 2b).

## 6. Example 4: rate limit (before, with state, single route)

### `lib/src/middleware/rate_limit.dart`

```dart
import 'package:relic/relic.dart';

import '../core/http/json_response.dart';

/// Fixed-window rate limiter: at most [maxRequests] per [window] per client
/// IP. Over the limit → `429 Too Many Requests` with a `retry-after` header.
///
/// Example of a middleware with **state**: the counters live in the closure,
/// so each `rateLimit(...)` call creates an independent limiter.
/// In-memory and per process — use Redis or similar when running several
/// instances.
Middleware rateLimit({
  required int maxRequests,
  Duration window = const Duration(minutes: 1),
  DateTime Function() clock = DateTime.now,
}) {
  final hits = <String, ({DateTime start, int count})>{};

  return (Handler next) {
    return (Request req) {
      final now = clock();
      final key = req.connectionInfo.remote.address.toString();
      var entry = hits[key];
      if (entry == null || now.difference(entry.start) >= window) {
        entry = (start: now, count: 0);
      }
      entry = (start: entry.start, count: entry.count + 1);
      hits[key] = entry;

      if (entry.count > maxRequests) {
        final retryAfter = window - now.difference(entry.start);
        final response = JsonResponse.error(429, 'Too many requests');
        return response.copyWith(
          headers: response.headers.transform(
            (h) => h['retry-after'] = ['${retryAfter.inSeconds + 1}'],
          ),
        );
      }
      return next(req);
    };
  };
}
```

Notes:

- **Returning a `Response`** directly (instead of throwing) is the other way to stop a request. Use it when you need custom headers like `retry-after`.
- The client IP is `req.connectionInfo.remote.address`. Behind a proxy or load balancer, read `x-forwarded-for` instead.
- `clock` is injectable so tests can move time forward.

Register on one route only, here product creation. The route class takes it as an option:

```dart
      ..post(
        '/',
        writeLimit == null ? _controller.store : writeLimit!(_controller.store),
      )
```

and `api_routes.dart` passes it next to the auth rules:

```dart
    ..inject(
      ProductRoutes(
        productController,
        middleware: [authenticated, adminWrites],
        writeLimit: rateLimit(maxRequests: 30),
      ),
    );
```

## 7. Example 5: locale (passes data to handlers)

### `lib/src/middleware/locale.dart`

```dart
import 'package:relic/relic.dart';

/// Request-scoped value. ContextProperty instances must be top-level
/// globals (never created per request).
final _localeProperty = ContextProperty<String>('locale');

extension RequestLocaleX on Request {
  /// The language chosen by [locale] middleware, e.g. `fr`.
  String get locale => _localeProperty.get(this);
}

/// Picks the client's language from `accept-language` (first supported
/// match, else [fallback]) and stores it on the request for handlers.
///
/// Example of a middleware that **passes data to handlers** via
/// [ContextProperty]; controllers read it with `req.locale`.
Middleware locale({
  Set<String> supported = const {'en', 'fr', 'ar'},
  String fallback = 'en',
}) {
  return (Handler next) {
    return (Request req) {
      final header = req.headers['accept-language']?.firstOrNull ?? '';
      final wanted = header
          .split(',')
          .map((part) => part.split(';').first.trim().toLowerCase())
          .map((tag) => tag.split('-').first);
      _localeProperty[req] = wanted.firstWhere(
        supported.contains,
        orElse: () => fallback,
      );
      return next(req);
    };
  };
}
```

Register globally: `..use('/', locale())`. Then **use it in any controller**:

```dart
import '../middleware/locale.dart';

Future<Response> index(Request req) async {
  final lang = req.locale; // 'en' | 'fr' | 'ar'
  // ... pick translated messages, format dates, etc.
}
```

Rules for request data:

- `ContextProperty` must be a **top-level** `final` (Relic allows at most 1024). Never create one inside the middleware.
- `_prop[req] = value` sets it, `_prop.get(req)` reads it (throws if not set), and `_prop[req]` reads it as nullable.
- Expose it with an extension getter (`req.locale`), the same as `req.requestId` in `request_id.dart`.

---

## 8. Test it

### Unit test without a database: `test/unit/middleware_test.dart`

Serve a tiny app with only the middleware under test in front of a dummy handler:

```dart
import 'dart:io';

import 'package:play_with_relic/src/core/http/json_response.dart';
import 'package:play_with_relic/src/middleware/error_handler.dart';
import 'package:play_with_relic/src/middleware/locale.dart';
import 'package:play_with_relic/src/middleware/rate_limit.dart';
import 'package:play_with_relic/src/middleware/require_json.dart';
import 'package:play_with_relic/src/middleware/response_time.dart';
import 'package:play_with_relic/src/middleware/security_headers.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Middleware tests without a database: each test serves a tiny app with
/// only the middleware under test in front of a dummy handler.
void main() {
  late RelicApp app;
  late Uri base;
  final client = HttpClient();

  Future<void> serve(List<Middleware> middleware, Handler handler) async {
    app = RelicApp()..use('/', errorHandler());
    for (final m in middleware) {
      app.use('/', m);
    }
    app.any('/**', handler);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  }

  Future<HttpClientResponse> send(
    String method, {
    Map<String, String> headers = const {},
  }) async {
    final req = await client.openUrl(method, base.resolve('/x'));
    headers.forEach(req.headers.set);
    final res = await req.close();
    await res.drain<void>();
    return res;
  }

  Response ok(Request req) => JsonResponse.ok({'ok': true});

  tearDown(() => app.close());
  tearDownAll(() => client.close(force: true));

  test('responseTime adds x-response-time', () async {
    await serve([responseTime()], ok);
    final res = await send('GET');
    expect(res.headers.value('x-response-time'), matches(RegExp(r'^\d+ms$')));
  });

  test('securityHeaders adds the security headers', () async {
    await serve([securityHeaders()], ok);
    final res = await send('GET');
    expect(res.headers.value('x-content-type-options'), 'nosniff');
    expect(res.headers.value('x-frame-options'), 'DENY');
    expect(res.headers.value('cache-control'), 'no-store');
  });

  test('requireJson rejects non-JSON bodies with 415', () async {
    await serve([requireJson()], ok);
    expect((await send('POST')).statusCode, 415);
    expect(
      (await send('POST', headers: {'content-type': 'text/plain'})).statusCode,
      415,
    );
    expect(
      (await send(
        'POST',
        headers: {'content-type': 'application/json; charset=utf-8'},
      )).statusCode,
      200,
    );
    expect((await send('GET')).statusCode, 200); // no body → not checked
  });

  test('rateLimit returns 429 + retry-after over the limit', () async {
    await serve([rateLimit(maxRequests: 2)], ok);
    expect((await send('GET')).statusCode, 200);
    expect((await send('GET')).statusCode, 200);
    final blocked = await send('GET');
    expect(blocked.statusCode, 429);
    expect(int.parse(blocked.headers.value('retry-after')!), greaterThan(0));
  });

  test('rateLimit resets after the window', () async {
    var now = DateTime(2026);
    await serve([
      rateLimit(
        maxRequests: 1,
        window: const Duration(seconds: 10),
        clock: () => now,
      ),
    ], ok);
    expect((await send('GET')).statusCode, 200);
    expect((await send('GET')).statusCode, 429);
    now = now.add(const Duration(seconds: 11));
    expect((await send('GET')).statusCode, 200);
  });

  test('locale stores the best supported language on the request', () async {
    String? seen;
    await serve([locale()], (req) {
      seen = req.locale;
      return ok(req);
    });
    await send('GET', headers: {'accept-language': 'de-DE, fr;q=0.8'});
    expect(seen, 'fr');
    await send('GET', headers: {'accept-language': 'ja'});
    expect(seen, 'en');
    await send('GET');
    expect(seen, 'en');
  });
}
```

### Integration test: inside the resource's test file

Check that the middleware is really wired in the app (added to `test/integration/products_api_test.dart`):

```dart
  test('POST without JSON content-type returns 415', () async {
    final req = await client.postUrl(base.resolve('/api/v1/products'));
    req.headers.set('authorization', 'Bearer $adminToken');
    req.headers.contentType = ContentType.text;
    req.write('name=x');
    final res = await req.close();
    await res.drain<void>();
    expect(res.statusCode, 415);
  });

  test('missing token is checked before content-type (401)', () async {
    final req = await client.postUrl(base.resolve('/api/v1/products'));
    req.headers.contentType = ContentType.text;
    final res = await req.close();
    await res.drain<void>();
    expect(res.statusCode, 401);
  });

  test('global middleware adds timing and security headers', () async {
    final res = await (await client.getUrl(base.resolve('/health'))).close();
    await res.drain<void>();
    expect(res.headers.value('x-response-time'), isNotNull);
    expect(res.headers.value('x-content-type-options'), 'nosniff');
  });
```

## 9. Checklist

1. Create `lib/src/middleware/<name>.dart` with a factory returning `Middleware`.
2. Decide the kind (before, after or context) and how it stops a request (throw an `AppException` or return a `Response`).
3. Register it in the right place: global (`app.dart`), group (`XxxRoutes.injectIn`) or a single route (`mw(handler)`). Check the order.
4. If it passes data: add a top-level `ContextProperty` and a `Request` extension getter.
5. Add a unit test in `test/unit/middleware_test.dart` and an integration assertion for the wiring.
6. If it adds a config option, add the key to `.env.example` and `AppConfig._fromLookup`.
7. Run `dart format .`, `dart analyze` (no issues) and `dart test` (all pass).
8. If clients can see the behavior (new status codes or headers), document it in `lib/src/docs/openapi_spec.dart` (the Swagger UI at `/docs`).

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| Middleware doesn't run on 404 / 405 | It's registered with `group.use` / `router.use`; those only run for matched routes. Register it globally in `app.dart`. |
| An error becomes a plain 500 or bypasses your middleware | `errorHandler()` must be the **last** global `use` (innermost). |
| 415 returned when the token is missing | Registration order: register `authenticate` **before** `requireJson` on the same path. |
| Error when reading `req.locale` (value not set) | The middleware that sets it isn't registered for that route. |
| Rate limit not shared between server instances | It's in memory per process; use Redis or similar for multiple instances. |
| Headers added in "after" code are missing | You didn't return `result.copyWith(...)`, or the result wasn't a `Response`. |

In Claude Code you can also just say *"add a middleware that ..."*. The project's `new-middleware` skill follows these rules.
