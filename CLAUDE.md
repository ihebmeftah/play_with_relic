# play_with_relic

REST API in Dart on [Relic](https://docs.dartrelic.dev/) 2.0.x (`package:relic`), layered MVC, PostgreSQL via the **drift** ORM.

## Commands

- `make db-up` — start PostgreSQL 17 + pgAdmin (docker compose, reads `.env`). `make db-down` stops, `make db-reset` **deletes all data**, `make db-psql` opens psql, `make db-logs`
- `make serve` / `dart run bin/play_with_relic.dart` — run on <http://127.0.0.1:8080> (exits with a hint if Postgres is unreachable)
- `make dev` — run with hot reload (`--enable-vm-service`)
- `make gen` (`dart run build_runner build`) — regenerate `*.g.dart` / `*.freezed.dart` after changing any `@freezed` class or drift table; `make watch` keeps it running
- `dart analyze` — must report **No issues found!** before finishing. Generated files are excluded from analysis, so also run `dart test` (compile errors in generated code only show there)
- `dart test` — needs `make db-up`. `make test-unit` runs DB-free unit tests only
- `dart format .`
- pgAdmin: <http://localhost:5050> (no login; server "play_with_relic (docker)" pre-registered, password = `DB_PASSWORD`)

Config: `AppConfig.load()` reads `.env` (via `package:dotenv`); real env vars override `.env`, which overrides defaults. HTTP keys: `HOST`, `PORT`, `API_KEY`, `CORS_ORIGIN`, `LOG_REQUESTS`. DB keys (`DatabaseConfig`): `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_TEST_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_SSL`, `DB_LOG_SQL`. docker-compose reads the same `.env`. `.env` is gitignored — document new keys in `.env.example` and add them to `AppConfig._fromLookup`.

## Architecture (request flow)

```text
bin/ → app.dart       composition root (db → repos → services → controllers) + global middleware
     → routes/        RouterInjectable classes; mount controllers + route-scoped middleware
     → controllers/   HTTP only: parse Request → DTO → call service → JsonResponse
     → services/      business rules; throw AppException subclasses; NO relic, NO drift
     → repositories/  interface + Drift implementation; map table rows ↔ entities
     → models/        drift table definitions (`users_table.dart` → generated `UserRow`, `UsersCompanion`)
     → entities/      pure domain objects (freezed, no JSON, no framework)
database/    AppDatabase (@DriftDatabase: table list, schemaVersion, migrations, ping) + connection.dart (PgDatabase)
dtos/        freezed + json_serializable. Request DTOs: acanthis schema in `<x>_schemas.dart` + `Xxx.validated(json)`; response DTOs: `fromEntity` + generated `toJson`
middleware/  Middleware factories: error_handler, request_id, cors, api_key_auth
core/        exceptions/, http/ (JsonResponse, Request.readJsonObject, shared path params), validation/validate.dart
docker/      postgres init script (creates DB_TEST_NAME), pgadmin servers.json
```

## Rules

- Dependencies point downward only. Services/entities/dtos must not import `package:relic` or `package:drift`. Only `models/`, `database/` and `repositories/` touch drift.
- Controllers never touch repositories or the database directly and never return entities — map via a response DTO.
- Repositories return entities, never drift row classes. Map with a private `extension on XxxRow { Xxx toEntity() }`.
- Entities and DTOs use `@freezed` (`abstract class X with _$X`); add `const X._();` only when the class has custom methods.
- Input validation uses **acanthis** (Zod/Joi-style): `object({...})`, `string().email()`, `.partial()` for PATCH, `.refine(...)` for custom rules. Validate with `validate(schema, json, Dto.fromJson)` → `ValidationException({field: message})`. Unknown keys are stripped. A `nullable()` field is still *required*; use `.optionals([...])` for optional keys.
- Controllers call `Dto.validated(json)`, never `Dto.fromJson` (that skips validation).
- Never edit generated `*.g.dart` / `*.freezed.dart` files.
- Errors: throw `AppException` subclasses (`NotFoundException`, `ConflictException`, `ValidationException`, …); `errorHandler()` renders `{"error": {status, message, details?}}`.
- JSON responses only via `JsonResponse.ok/created/noContent/error`, payloads wrapped as `{"data": ...}`.
- Typed path params: declare once as consts in `core/http/path_params.dart`, read with `req.pathParameters.get(idParam)`.
- `ContextProperty` instances must be top-level globals (Relic limit: 1024).
- New resource → `new-resource` skill. New middleware → `new-middleware` skill. Relic API questions → `relic-api` skill.
- Every new endpoint gets an integration test in `test/integration/` (real Postgres test DB); every service gets unit tests in `test/unit/` with a fake repository from `test/support/`.

## Database (drift + PostgreSQL) gotchas

- Timestamps: use `customType(PgTypes.timestampWithTimezone)` with `.withDefault(now())` (from `drift_postgres`). Drift's built-in `dateTime()` + `currentDateAndTime` emit SQLite-only `strftime` and break on Postgres. Wrap values as `PgDateTime(dt)`, read with `.dateTime`.
- Any file declaring a `@DriftDatabase` must import `package:drift_postgres/drift_postgres.dart` when tables use `PgTypes` (the generated part needs it).
- `withLength(...)` on text columns is a client-side check only; Postgres gets plain `text`. Real validation lives in acanthis schemas.
- Schema changes: edit the table, bump `schemaVersion` in `AppDatabase`, add an `onUpgrade` step, `make gen`. `onCreate` only runs on an empty DB (dev shortcut: `make db-reset`).
- Unique violations surface as `ServerException` code `23505` — repositories convert them to `ConflictException`.
- One connection (`PgDatabase`), queries run sequentially. Don't swap in a `Pool` via `PgDatabase.opened`: drift_postgres runs transactions as BEGIN/COMMIT statements, which a pool may spread across connections.
- Tests run with `concurrency: 1` (`dart_test.yaml`) because files share the test DB; integration tests clear tables in `setUp`.

## Relic gotchas (verified against relic_core 2.0.1)

- `app.use(path, mw)` runs only for **matched** routes. Global middleware therefore lives on the outer `RelicApp` that forwards `any('/**', router.asHandler)` (see `lib/src/app.dart`).
- Same-path `use`: first registered = outermost.
- No `Response.created` → use `Response(201, ...)` (wrapped by `JsonResponse.created`).
- Set content type via `Body.fromString(..., mimeType: MimeType.json)`, not a header.
- `serve()` is an extension from `package:relic/relic.dart` (re-exports relic_io).
