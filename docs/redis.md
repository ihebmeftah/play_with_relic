# Redis

Redis is optional. With `REDIS_URL` set (the default in `.env.example`, served by `make db-up`), the API keeps shared, short-lived state there, so **several API servers can run behind one load balancer**. Without it, the same code runs on in-memory versions, which only works for one server. Tests use the in-memory versions, apart from `multi_server_test.dart` and `redis_store_test.dart`.

PostgreSQL stays the place where data is actually stored: users, sessions, refresh tokens and messages never live only in Redis.

## What lives in Redis

| Use | Keys / channel (`pwr:` prefix) | Where | Notes |
| --- | --- | --- | --- |
| Realtime fan-out | channel `pwr:realtime` | `realtime/realtime_hub.dart` over `MessageBus` | Every event is published as a ready-made delivery (`{to, frame, close?, sessions?}`). Each server writes it to the sockets it holds. |
| Presence across servers | same channel (`conn`/`disc`/`snap`/`hello`/`bye`) | `RealtimeHub` | Each server announces its connects and disconnects, plus a snapshot every 10 s. A server silent for 35 s (crashed) is forgotten, and the live server with the lowest id reports its accounts offline. |
| Rate limits | `rl:<name>:ip:<ip>`, `rl:login:email:<email>` | `middleware/rate_limit.dart`, `AuthService.login` (`RateLimiter`) | login 20 / 15 min per IP, register 10 / h, refresh 60 / min. An email is locked for 15 min after 5 failed logins. Exceeding a limit answers 429 with `Retry-After`. `RATE_LIMIT=false` disables both. |
| Auth check cache | `auth:session:<id>`, `auth:user:<id>`, `auth:admin:<id>` (30 s) | `repositories/cached/` | This is the per-request `ensureActive` check. Every write through the repositories drops the entry (revoke, deactivate, permission change…), so a revoked session or deactivated user is refused at once. |
| Dashboard cache | `dash:<admin>:v<n>:…` (30 s), `ver:ws:<admin>` | `DashboardController`, `Versioned*Repository`, `CachedUserRepository` | Task, project and user writes increase the workspace's version, so the next read rebuilds the dashboard. Only `team.online` can be up to 30 s old. |
| GeoIP cache | `geo:<ip>` (1 day, unknown places 1 h) | `core/geo/cached_geo_locator.dart` | Fewer calls to ip-api.com, shared by all servers and kept across restarts. |

## Code layout

- `core/cache/key_value_store.dart`: the `KeyValueStore` port (get/set with expiry, atomic `increment`, `timeToLive`, `delete`) plus `MemoryKeyValueStore`. `redis_key_value_store.dart` is the Redis version. `rate_limiter.dart` and `cache_versions.dart` are built on the port.
- `core/messaging/message_bus.dart`: the `MessageBus` port, plus `LocalMessageBus` (synchronous, one process) and `InMemoryBroker` (several "servers" in one test process). `redis_message_bus.dart` is the Redis version.
- `core/redis/redis_connection.dart`: the command connection (from `package:dart_valkey`). `infrastructure.dart`: `Infrastructure.connect(config.redis)` → `{store, bus}`, or `Infrastructure.inMemory()`. `bin/` connects it and passes it to `buildApp(..., infra:)`, then closes it on shutdown.

Services only see the ports, so they stay free of Redis. The repository decorators in `repositories/cached/` are wired in `app.dart`.

## Failure behaviour

- **At startup:** `REDIS_URL` set but unreachable → the server exits with a hint, like for Postgres.
- **At runtime:** the store fails soft. Reads miss and writes are dropped, so requests fall back to the database. Rate limits let requests through. Errors are logged at most once a minute. The client reconnects with backoff, and the subscriber re-subscribes by itself.
- **While Redis is down:** realtime events do not reach the *other* servers. Clients refetch after their socket reconnects.
- **Command timeouts:** `dart_valkey` pairs replies with commands in order. A timed-out command's reply would be read as the next command's, so `RedisConnection.run` replaces the client after any timeout.

## Adding a cached thing

1. Pick a namespace (`foo:<id>`) and a short TTL.
2. Read through the cache in a decorator or the controller.
3. On **every** write path, delete the key (or bump a `CacheVersions` scope and put the version in the key).
4. Test it with `MemoryKeyValueStore(now: ...)`, and add a case to `multi_server_test.dart` if other servers must see it.

## Commands

- `make db-up`: starts Postgres, Redis and pgAdmin.
- `make redis-cli`: opens `redis-cli`, for example `--scan --pattern 'pwr:*'` or `MONITOR`.
- `make redis-logs`: follows the Redis logs.
- Tests use database `REDIS_TEST_DB` (15), which `multi_server_test.dart` and `redis_store_test.dart` flush.
