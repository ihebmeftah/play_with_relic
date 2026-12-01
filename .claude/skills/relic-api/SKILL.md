---
name: relic-api
description: Verified quick reference for the Relic 2.0.x Dart web framework API (routing, path/query params, request body, responses, headers, middleware, context, serving). Use whenever writing or debugging code that uses package:relic, before guessing an API.
---

# Relic 2.0.x reference (verified against relic_core 2.0.1 source)

Docs: https://docs.dartrelic.dev/ — source: `~/.pub-cache/hosted/pub.dev/relic_core-2.0.1/lib/src/`. If unsure, grep the source rather than guess.

## App & serving
```dart
import 'package:relic/relic.dart'; // re-exports relic_core + relic_io (serve)
final app = RelicApp();
final server = await app.serve(address: InternetAddress.loopbackIPv4, port: 8080, noOfIsolates: 1);
await app.close(grace: const Duration(seconds: 5));
```
Hot reload: `dart run --enable-vm-service bin/play_with_relic.dart`.

## Routing (`RelicRouter = Router<Handler>`; `RelicApp` implements it)
- `get/post/put/delete/patch/head/options(path, handler)`, `add(Method.x, path, h)`, `anyOf({Method.put, Method.patch}, path, h)`, `any(path, h)`
- `router.group('/prefix')` → sub-router; `router.attach('/prefix', sub)`
- `router.inject(injectable)` — a class implementing `RouterInjectable` with `void injectIn(RelicRouter r)`
- `router.fallback = respondWith((req) => ...)` — custom 404 (top-most fallback wins). 405 is automatic with an `allow` header.
- Patterns: `/:id` param, `*` one segment, `/**` tail (`req.remainingPath`)
- `router.asHandler` turns a router into a Handler.

## Path & query params
```dart
const idParam = IntPathParam(#id);          // also DoublePathParam, NumPathParam, PathParam<T>(#x, parse)
req.pathParameters.get(idParam)             // int; throws FormatException on bad input
req.pathParameters(idParam)                 // int? (null if the route has no such param)
req.rawPathParameters[#id]                  // String?
const pageParam = IntQueryParam('page');
req.queryParameters(pageParam) ?? 1         // int?
req.queryParameters.raw['q']                // String?
req.url.queryParametersAll['tag']           // List<String>?
```

## Request
- `await req.readAsString()` (once only!) then `jsonDecode(...)`; forms: `req.urlEncodedForm()`, `req.multipartForm()`
- `req.method` (`Method.get`, …), `req.url`, `req.headers['x-name']` → `Iterable<String>?`; typed: `req.headers.authorization`, `req.headers.userAgent`
- Size limit: `req.read(maxLength: n)` throws `MaxBodySizeExceeded`.

## Responses
`Response.ok / noContent / notModified / badRequest / unauthorized / forbidden / notFound / contentTooLarge / internalServerError / notImplemented`; redirects `movedPermanently / found / seeOther(Uri)`; any other status: `Response(201, body: ...)`.
Body: `Body.fromString(s, mimeType: MimeType.json)`, `Body.fromData(bytes)`, `Body.empty()`. Content-type/length headers are ignored — use `mimeType:`.
Headers: `Headers.build((h) => h['x'] = ['v'])`; `response.copyWith(headers: response.headers.transform((h) => ...))`.

## Middleware
`typedef Middleware = Handler Function(Handler next)`. A handler returns `Result` (`Response | WebSocketUpgrade | Hijack`) — check `is Response` before modifying.
- `app.use('/path', mw)` applies to matched routes at/below the path; skipped on 404/405. Shorter path wraps longer; same path: first registered is outermost.
- Built-in: `logRequests({Logger? logger})`. Legacy: `const Pipeline().addMiddleware(m).addHandler(h)`.
- Context: top-level `final p = ContextProperty<T>('name');` → `p[req] = v; p.get(req); p[req]` (nullable).
