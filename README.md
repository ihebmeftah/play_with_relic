# play_with_relic

A REST API written in Dart with the [Relic](https://docs.dartrelic.dev/) web framework. It is organised as a layered **MVC** application, stores data in **PostgreSQL** through **[`package:orm`](https://github.com/medz/dart-orm)** (6.0.0-beta.12), validates input with **acanthis** schemas (Joi/Zod-style), and uses **freezed** for immutable data classes. Admins and users live in separate tables (each user belongs to an admin) and log in with a **JWT** (bcrypt-hashed passwords, `role` claim `admin` / `user`), and every endpoint is documented in **Swagger UI** at `/docs`.

It currently exposes one resource, `users`, built so that new resources can copy its pattern file-for-file.

---

## Contents

- [Documentation](#documentation)
- [Quick start](#quick-start)
- [How a request flows](#how-a-request-flows)
- [Project structure](#project-structure)
- [Layers in detail](#layers-in-detail)
- [Middleware](#middleware)
- [API reference](#api-reference)
- [Configuration](#configuration)
- [Database](#database)
- [Testing](#testing)
- [Packages used](#packages-used)
- [Make commands](#make-commands)
- [Adding a new resource](#adding-a-new-resource)
- [Claude Code setup](#claude-code-setup)

---

## Documentation

| Read this | When you want to |
| --- | --- |
| **Swagger UI**: <http://127.0.0.1:8080/docs> (spec: `/openapi.json`) | Browse and try every endpoint (start the server with `make serve`) |
| [docs/adding-a-feature.md](docs/adding-a-feature.md) | Add a new resource, file by file (model → migration → … → tests → Swagger) |
| [docs/adding-middleware.md](docs/adding-middleware.md) | Write, register (global / group / single route) and test middleware |
| [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md) | Understand login, JWT and roles, 401 vs 403, and protect an endpoint |
| [docs/database-migrations.md](docs/database-migrations.md) | Change the database schema with `package:orm`: drafted and hand-written migrations, troubleshooting |
| [CLAUDE.md](CLAUDE.md) | See the architecture rules, conventions and known pitfalls in one page |

---

## Quick start

Requirements: Dart SDK **3.13+**, Docker (with Compose).

```bash
cp .env.example .env    # adjust values if needed
make db-up              # start PostgreSQL 17 + pgAdmin, waits until healthy
make gen                # run code generation (orm client, freezed, json_serializable)
make serve              # http://127.0.0.1:8080
```

Try it:

```bash
curl http://127.0.0.1:8080/health

# Log in as the admin from .env (ADMIN_EMAIL / ADMIN_PASSWORD) and keep the token
TOKEN=$(curl -s -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"admin12345"}' \
  | sed -E 's/.*"accessToken":"([^"]+)".*/\1/')

curl -X POST http://127.0.0.1:8080/api/v1/users \
  -H 'content-type: application/json' \
  -H "authorization: Bearer $TOKEN" \
  -d '{"name":"Ada","email":"ada@example.com","password":"ada-pass-123"}'

curl http://127.0.0.1:8080/api/v1/users -H "authorization: Bearer $TOKEN"
```

pgAdmin is at <http://localhost:5050>. The server **"play_with_relic (docker)"** is already registered; the password is the `DB_PASSWORD` from `.env` (default `relic`).

If PostgreSQL is not reachable, `make serve` exits immediately with a hint instead of starting a broken server.

---

## How a request flows

### At startup (`bin/play_with_relic.dart`)

```text
AppConfig.load()            .env + environment variables
   │
   ▼
openDatabase + ping         exits with a hint if PostgreSQL is unreachable (make db-up)
   │
   ▼
migrateDatabase             applies pending migrations from database/migrations/history.dart
   │
   ▼
bootstrapAdmin              creates the first admin from ADMIN_EMAIL / ADMIN_PASSWORD if none exists
   │
   ▼
buildApp → serve            http://127.0.0.1:8080
```

### For each request

```text
HTTP request
   │
   ▼
┌──────────────────── Global middleware (lib/src/app.dart) ────────────────────┐
│ requestLogger → requestId → cors → errorHandler                              │
└──────────────────────────────────────────────────────────────────────────────┘
   │
   ▼
Router (routes/api_routes.dart)    matches method + path, then applies the route's access rule:
   │
   │   public           GET /health, GET /docs, GET /openapi.json, POST /api/v1/auth/login|register
   │   authenticated    GET /api/v1/auth/me
   │                      → authenticate: Bearer JWT → req.auth            (401 otherwise)
   │   admin            /api/v1/users[/:id] (all methods; only the admin's own users)
   │                      → authenticate → requireRole(admin)              (403 otherwise)
   ▼
Controller (controllers/)   reads the request (and req.auth), validates input into a DTO
   │
   ▼
Service (services/)         business rules: unique email, bcrypt hashing, JWT issuing,
   │                        email unique across admins+users, users scoped to their admin
   ▼
Repository (repositories/)  orm queries, maps XxxRow ⇄ entities
   │
   ▼
PostgreSQL (models/ = orm @Table classes, migrations in database/migrations/)
```

On the way back, the controller turns the returned **entity** into a **response DTO** and wraps it as `{"data": ...}`. The password hash only goes as far as `AuthService` (to check a login) and never appears in a response. `/docs` and `/openapi.json` don't reach a service: `DocsController` serves the Swagger UI page and the spec from `docs/openapi_spec.dart`.

If anything throws on the way, `errorHandler` turns it into a JSON error:

| Exception | Status |
| --- | --- |
| `BadRequestException` (empty body, bad JSON) or `FormatException` (non-integer `:id`) | 400 |
| `UnauthorizedException` (no/invalid/expired token, wrong login) | 401 |
| `ForbiddenException` (not an admin) | 403 |
| `NotFoundException` (incl. another admin's user) | 404 |
| `ConflictException` (duplicate email) | 409 |
| `ValidationException` (acanthis schema failed) | 422 |
| anything else | 500 (logged, details hidden) |

Details: [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md).

---

## Project structure

```text
play_with_relic/
├── bin/
│   └── play_with_relic.dart        # entry point: config, DB check, migrate, bootstrap admin, serve, graceful shutdown
├── lib/
│   ├── play_with_relic.dart        # public exports (buildApp, bootstrapAdmin, AppConfig, openDatabase, buildOpenApiSpec, ...)
│   └── src/
│       ├── app.dart                # composition root: wires everything + global middleware; bootstrapAdmin
│       ├── config/
│       │   └── app_config.dart     # AppConfig + DatabaseConfig + AuthConfig, loaded from env / .env
│       ├── routes/                 # URL → controller mapping + access rules
│       │   ├── api_routes.dart     #   builds the router, access rules, /api/v1 group, JSON 404 fallback
│       │   ├── health_routes.dart  #   GET /health
│       │   ├── docs_routes.dart    #   GET /docs (Swagger UI) + GET /openapi.json
│       │   ├── auth_routes.dart    #   /auth/login + /auth/register (public), /auth/me
│       │   └── user_routes.dart    #   /users CRUD + its middleware list
│       ├── controllers/            # HTTP layer (the "C" in MVC)
│       │   ├── health_controller.dart
│       │   ├── docs_controller.dart    # serves the spec + Swagger UI HTML
│       │   ├── auth_controller.dart
│       │   └── user_controller.dart
│       ├── services/               # business logic, framework-free
│       │   ├── auth_service.dart   #   login (admins + users), admin sign-up, "me", first-admin bootstrap
│       │   ├── user_service.dart   #   CRUD on the caller's users, password hashing
│       │   └── email_rules.dart    #   email must be free in admins and users
│       ├── repositories/           # data access (interface + orm implementation)
│       │   ├── admin_repository.dart
│       │   └── user_repository.dart
│       ├── models/                 # orm @Table row classes (the "M" in MVC)
│       │   └── models.dart
│       ├── entities/               # pure domain objects (freezed)
│       │   ├── admin.dart
│       │   ├── user.dart           #   has adminId (owner)
│       │   ├── account.dart        #   AdminAccount | UserAccount (for auth)
│       │   └── role.dart           #   user | admin (JWT claim, not stored)
│       ├── dtos/                   # request/response shapes (the "V" for a JSON API)
│       │   ├── auth/
│       │   │   ├── auth_schemas.dart           # login + register schemas
│       │   │   ├── login_dto.dart
│       │   │   ├── register_dto.dart
│       │   │   ├── account_response_dto.dart   # id, name, email, role, adminId?
│       │   │   └── auth_token_response_dto.dart  # accessToken, tokenType, expiresIn, user
│       │   └── user/
│       │       ├── user_schemas.dart       # acanthis validation schemas (name, email, password)
│       │       ├── create_user_dto.dart
│       │       ├── update_user_dto.dart
│       │       └── user_response_dto.dart  # includes adminId; never the password hash
│       ├── docs/
│       │   └── openapi_spec.dart   # hand-written OpenAPI 3.1 spec (Swagger)
│       ├── database/
│       │   ├── app_database.db.dart        # GENERATED typed client (make gen-orm)
│       │   ├── app_database.snapshot.dart  # GENERATED schema snapshot
│       │   ├── connection.dart     # openDatabase (PostgresDriver), migrateDatabase, ping
│       │   └── migrations/         # reviewed migrations + history.dart
│       │       ├── v001_initial.dart
│       │       ├── v002_add_auth_to_users.dart   # password_hash + role (hand-written)
│       │       └── v003_split_admins_from_users.dart  # admins table, users.admin_id (hand-written)
│       ├── middleware/
│       │   ├── request_logger.dart # pretty access log (outermost)
│       │   ├── request_id.dart
│       │   ├── cors.dart
│       │   ├── error_handler.dart  # AppException → JSON error
│       │   ├── authenticate.dart   # Bearer JWT → req.auth (401)
│       │   └── require_role.dart   # role check (403), writeMethods
│       └── core/
│           ├── exceptions/app_exception.dart   # AppException + 400/401/403/404/409/422 subclasses
│           ├── http/json_response.dart         # JsonResponse.ok / created / noContent / error
│           ├── http/request_extensions.dart    # req.readJsonObject()
│           ├── http/path_params.dart           # shared typed path params (idParam)
│           ├── security/password_hasher.dart   # PasswordHasher + BcryptPasswordHasher
│           ├── security/token_service.dart     # TokenService + JwtTokenService, AuthClaims
│           └── validation/validate.dart        # acanthis issues → ValidationException
├── test/
│   ├── unit/                       # services, auth middleware, tokens, config, logger (no DB)
│   ├── integration/                # real HTTP server + real PostgreSQL test DB (users, auth, docs)
│   └── support/                    # test fakes (FakeUserRepository, FakePasswordHasher)
├── docs/                           # developer guides (see "Documentation" above)
│   ├── adding-a-feature.md
│   ├── adding-middleware.md
│   ├── authentication-and-authorization.md
│   └── database-migrations.md
├── docker/
│   ├── postgres/init/              # creates the test database on first start
│   └── pgadmin/servers.json        # pre-registers the server in pgAdmin
├── docker-compose.yml              # postgres + pgadmin
├── .env.example                    # all config keys (copy to .env), incl. JWT_* / BCRYPT_COST / ADMIN_*
├── build.yaml                      # code generation options
├── dart_test.yaml                  # tests run one file at a time (shared DB)
├── makefile
├── CLAUDE.md                       # conventions for Claude Code
└── .claude/ , .mcp.json            # Claude Code agents, skills, settings, MCP servers
```

Files ending in `.g.dart`, `.freezed.dart`, `.db.dart` and `.snapshot.dart` are **generated**. Never edit them by hand; run `make gen`.

---

## Layers in detail

| Layer | Folder | Responsibility | May import |
| --- | --- | --- | --- |
| **Routes** | `routes/` | Map method + path to a controller method; attach route-scoped middleware. Each resource is a `RouterInjectable` class mounted into the `/api/v1` group. | controllers, middleware |
| **Controllers** | `controllers/` | HTTP only: read params/body, validate into a DTO, call the service, return `JsonResponse`. | services, DTOs, `relic` |
| **Services** | `services/` | Business rules. Throw `AppException` subclasses. **No Relic, no orm.** | repositories (interface), entities, DTOs |
| **Repositories** | `repositories/` | Database queries with the generated orm client; convert rows to entities; turn Postgres unique violations into `ConflictException`. | models, database, entities |
| **Models** | `models/` | `@Table` row classes (`UserRow`) — input of the orm generator. | `package:orm/schema.dart` |
| **Entities** | `entities/` | Immutable domain objects (`User`) with `copyWith` and value equality. No JSON, no DB. | `freezed_annotation` |
| **DTOs** | `dtos/` | Request DTOs (validated input) and response DTOs (public JSON shape). | entities, `acanthis` |

Dependencies always point **downward**, so you can replace the database or the web framework without touching business logic.

### Validation (acanthis)

Each resource defines its rules once in a schema file:

```dart
final createUserSchema = object({
  'name': string().max(100).refine(onCheck: (v) => v.trim().isNotEmpty, ...).transform((v) => v.trim()),
  'email': string().email().max(254).toLowerCase(),
});
final updateUserSchema = createUserSchema.partial().refine(onCheck: (m) => m.isNotEmpty, ...);
```

Controllers call `CreateUserDto.validated(json)`. On failure the client gets a 422:

```json
{
  "error": {
    "status": 422,
    "message": "Validation failed",
    "details": { "email": "Value must be a valid email address" }
  }
}
```

Unknown fields are stripped, and transformations (trim, lowercase) are applied before the DTO is built.

---

## Middleware

| Middleware | Scope | What it does |
| --- | --- | --- |
| `requestLogger()` | global | One aligned, colored line per request: time, method, status + reason, duration, path, request ID (see below). Disable with `LOG_REQUESTS=false`. |
| `requestId()` | global | Gives every request an ID (or reuses an incoming `x-request-id`), stores it in the request context (`req.requestId`) and returns it in the `x-request-id` response header. |
| `cors()` | global | Answers `OPTIONS` preflight requests with 204 and adds `access-control-allow-*` headers. Origin from `CORS_ORIGIN`. |
| `errorHandler()` | global | Converts exceptions into JSON error responses. |
| `authenticate(tokens)` | `/api/v1/users`, `/auth/me`, `/auth/register` | Requires `Authorization: Bearer <jwt>`, verifies it, stores the claims as `req.auth` (401 otherwise). |
| `requireRole(Role.admin, only: writeMethods)` | `/api/v1/users` writes, `/auth/register` | 403 unless the caller's role is `admin`. |

Global middleware sits on an outer app that forwards everything to the router. Relic only runs `use(...)` middleware for routes that matched, so this is what makes logging, CORS and request IDs also apply to 404 and 405 responses.

Writing your own: [docs/adding-middleware.md](docs/adding-middleware.md). How `authenticate` and `requireRole` work, and how to protect an endpoint: [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md).

### Request log format

```text
19:22:39.970  POST     201 Created           25.0ms  /api/v1/users                 0ccfefd6893923ee
19:22:40.030  POST     401 Unauthorized       739µs  /api/v1/users                 24661c2cd422d9b9
19:22:40.043  POST     422 Unprocessable      4.2ms  /api/v1/users                 988df515b72699b9
19:22:40.074  GET      404 Not Found          2.1ms  /api/v1/users/6               d0697ec0bb1edfbe
```

In a terminal the method is colored by verb (GET green, POST blue, PUT/PATCH cyan, DELETE red) and the status by class (2xx green, 3xx cyan, 4xx yellow, 5xx red). Durations over 500 ms are yellow, and over 1 s red. Colors turn off automatically when the output isn't a terminal; set `NO_COLOR=1` to force plain text. The last column is the `x-request-id`, so you can match a log line to a client report.

---

## API reference

**Swagger UI:** <http://127.0.0.1:8080/docs> (the spec itself is at `/openapi.json`). It is written by hand in [lib/src/docs/openapi_spec.dart](lib/src/docs/openapi_spec.dart): update it with every endpoint change. `test/integration/docs_api_test.dart` fails if it documents a route that does not exist. To call protected routes: run `POST /api/v1/auth/login`, copy `accessToken`, click **Authorize** and paste it.

All responses are JSON. Successful payloads are wrapped in `{"data": ...}`; errors in `{"error": {"status", "message", "details?"}}`.

| Method | Path | Auth | Success | Errors |
| --- | --- | --- | --- | --- |
| GET | `/health` | – | 200 `{status, database, uptimeSeconds}` | 503 if the DB is down |
| GET | `/docs` | – | 200 Swagger UI (HTML) | |
| GET | `/openapi.json` | – | 200 OpenAPI 3.1 spec (not wrapped in `data`) | |
| POST | `/api/v1/auth/login` | – | 200 `{accessToken, tokenType, expiresIn, user}` | 401 wrong credentials, 422 |
| GET | `/api/v1/auth/me` | any token | 200 current user | 401 |
| POST | `/api/v1/auth/register` | admin | 201 | 401, 403, 409, 422 |
| GET | `/api/v1/users` | any token | 200 list | 401 |
| GET | `/api/v1/users/:id` | any token | 200 | 400 non-numeric id, 401, 404 |
| POST | `/api/v1/users` | admin | 201 | 400 bad JSON, 401, 403, 409 duplicate email, 422 |
| PUT / PATCH | `/api/v1/users/:id` | admin | 200 (partial update) | 400, 401, 403, 404, 409 (incl. last admin), 422 |
| DELETE | `/api/v1/users/:id` | admin | 204 | 401, 403, 404, 409 last admin |

Full details (bodies, rules, examples): Swagger UI at <http://127.0.0.1:8080/docs>.

Unknown routes return a JSON 404. A wrong method on a known route returns 405 with an `allow` header.

User object:

```json
{ "id": 1, "name": "Ada", "email": "ada@example.com", "role": "user",
  "createdAt": "2026-12-01T22:05:30.010418Z", "updatedAt": null }
```

---

## Configuration

Settings are read by `AppConfig.load()` in this order, highest priority first:

1. real environment variables (`PORT=9000 make serve`)
2. the `.env` file
3. defaults in `app_config.dart`

Invalid values (such as `PORT=abc`) stop startup with a clear error. `docker-compose.yml` reads the same `.env`.

| Key | Default | Purpose |
| --- | --- | --- |
| `HOST` / `PORT` | `127.0.0.1` / `8080` | HTTP bind address |
| `JWT_SECRET` | dev-only value | HMAC secret for access tokens, at least 32 chars. **Set it in production** (`openssl rand -base64 48`) |
| `JWT_TTL_MINUTES` | `60` | Access token lifetime |
| `BCRYPT_COST` | `10` | bcrypt work factor (each +1 doubles hashing time) |
| `ADMIN_EMAIL` / `ADMIN_PASSWORD` | – | First admin, created at startup when no admin exists |
| `ADMIN_NAME` | `Admin` | Name of that admin |
| `CORS_ORIGIN` | `*` | Allowed CORS origin |
| `LOG_REQUESTS` | `true` | Pretty request logging (`requestLogger()`); `NO_COLOR=1` disables colors |
| `DB_HOST` / `DB_PORT` | `localhost` / `5432` | PostgreSQL server |
| `DB_NAME` | `relic_app` | Main database |
| `DB_TEST_NAME` | `relic_app_test` | Database used by integration tests |
| `DB_USER` / `DB_PASSWORD` | `relic` / `relic` | Credentials |
| `DB_SSL` | `false` | Require SSL |
| `DB_LOG_SQL` | `false` | Print every SQL statement |
| `PGADMIN_PORT` / `PGADMIN_EMAIL` / `PGADMIN_PASSWORD` | `5050` / `admin@example.com` / `admin` | pgAdmin container |

`.env` is gitignored; `.env.example` is the committed template. When you add a key, add it to both and to `AppConfig._fromLookup`.

---

## Database

- **Engine:** PostgreSQL 17 (Docker), accessed through [`package:orm`](https://github.com/medz/dart-orm) `6.0.0-beta.12` (pre-release: pin the version, regenerate after upgrading).
- **Schema:** `@Table` classes in `models/models.dart`. `make gen-orm` generates the typed client `AppDatabase` (`db.users.create/get/update/delete/where/orderBy/all`).
- **Migrations** are reviewed Dart files in `database/migrations/`, listed in `history.dart`. The server (and the integration tests) apply pending ones at startup with `migrateDatabase(db)`; the ORM tracks them in the `_orm_migrations` table.
- **Timestamps:** `DateTime` columns are `TIMESTAMPTZ`. The ORM has no `now()` default, so the repository sets `createdAt`.
- **Schema changes:**
  1. Edit `models/models.dart`.
  2. `make gen-orm`.
  3. `make migration-draft V=3 NAME=add_avatar FROM=v002_add_auth_to_users` (`FROM` = the latest migration), then review the SQL.
  4. Append the migration to `migrations/history.dart`. Never edit an applied migration.

  Full guide, including changes the ORM can't draft (NOT NULL, rename, drop) and error fixes: [docs/database-migrations.md](docs/database-migrations.md).

  A database with tables the ORM did not create (e.g. from the old drift version) fails the catalog check: run `make db-reset` (which deletes all data).
- **Connection:** `PostgresDriver` with a connection pool; transactions via `db.transaction((tx) async { ... })`.

---

## Testing

```bash
make db-up       # integration tests need PostgreSQL
make test        # all tests
make test-unit   # unit tests only, no database needed
```

- **Unit tests** (`test/unit/`) cover services with an in-memory `FakeUserRepository` and `FakePasswordHasher`, DTO validation, JWT tokens, the `authenticate` / `requireRole` middleware, the request logger and config loading.
- **Integration tests** (`test/integration/`) start the real server on a random port, connect to the `relic_app_test` database, clear tables before each test and call the API over HTTP. They log in as a bootstrapped admin and cover login, roles (401/403), the CRUD flow, 404/409/422/400, the last-admin rule, CORS, request IDs and `/health`. `docs_api_test.dart` checks `/docs`, `/openapi.json`, and that every operation in the spec is a real route.
- Test files run one at a time (`dart_test.yaml`) because they share the test database.

---

## Packages used

### Runtime

| Package | Version | Why |
| --- | --- | --- |
| [relic](https://pub.dev/packages/relic) | ^2.0.1 | Web framework: routing, middleware, requests/responses, server |
| [orm](https://github.com/medz/dart-orm) | 6.0.0-beta.12 | ORM: model annotations, generated typed client, PostgreSQL driver, migrations (CLI `dart run orm`) |
| [freezed_annotation](https://pub.dev/packages/freezed_annotation) | ^3.1.0 | Annotations for immutable data classes |
| [json_annotation](https://pub.dev/packages/json_annotation) | ^4.12.0 | Annotations for JSON (de)serialization |
| [acanthis](https://pub.dev/packages/acanthis) | ^2.0.0 | Schema validation (Joi/Zod-style) for request bodies |
| [dotenv](https://pub.dev/packages/dotenv) | ^4.2.0 | Loads `.env` files |
| [bcrypt](https://pub.dev/packages/bcrypt) | ^1.2.2 | Password hashing |
| [dart_jsonwebtoken](https://pub.dev/packages/dart_jsonwebtoken) | ^3.4.1 | Signs and verifies JWT access tokens (HS256) |
| Swagger UI | 5.17.14 (CDN) | `/docs` page; loaded from jsDelivr by the browser, not a Dart dependency |

### Development

| Package | Version | Why |
| --- | --- | --- |
| [build_runner](https://pub.dev/packages/build_runner) | ^2.17.1 | Runs code generators (`make gen`) |
| [freezed](https://pub.dev/packages/freezed) | ^4.0.3 | Generates `copyWith`, equality, `toString` |
| [json_serializable](https://pub.dev/packages/json_serializable) | ^6.15.2 | Generates `fromJson` / `toJson` |
| [test](https://pub.dev/packages/test) | ^1.25.6 | Test runner |
| [lints](https://pub.dev/packages/lints) | ^6.0.0 | Recommended Dart lint rules |

### Infrastructure (Docker)

| Image | Purpose |
| --- | --- |
| `postgres:17-alpine` | Database (+ creates the test DB on first start) |
| `dpage/pgadmin4:9` | Web UI for the database at <http://localhost:5050> |

---

## Make commands

| Command | What it does |
| --- | --- |
| `make serve` | Run the server |
| `make dev` | Run with hot reload (`--enable-vm-service`) |
| `make seed` | Create the demo workspace: `admin@admin.com` and `user1`–`user5@gmail.com` (password `useruser`), 5 departments, 4 projects, 50 tasks, 11 meetings. Does nothing if it exists (a demo workspace from before meetings gets them added); development only |
| `make gen` / `make watch` | Code generation (orm + freezed) once / freezed on every change |
| `make gen-orm` | Regenerate the orm client from `models/models.dart` |
| `make migration-draft V=N NAME=x FROM=vNNN_y` | Draft the next migration |
| `make test` / `make test-unit` | All tests / unit tests only |
| `make analyze` / `make format` | Static analysis / formatting |
| `make check` | gen + format + analyze + test |
| `make db-up` / `make db-down` | Start / stop Postgres + pgAdmin (data kept) |
| `make db-reset` | Stop and **delete all database data** |
| `make db-psql` | Open a `psql` shell in the container |
| `make db-logs` | Follow Postgres logs |

---

## Adding a new resource

Mirror the `users` files. For a resource `product`:

1. `models/models.dart`: add a `@Table('products') ProductRow`; `make gen-orm`; draft + register a migration.
2. `entities/product.dart`: freezed entity.
3. `dtos/product/`: schemas + create/update/response DTOs.
4. `make gen`.
5. `repositories/product_repository.dart`: interface + orm implementation.
6. `services/product_service.dart`: business rules.
7. `controllers/product_controller.dart`: `index`, `show`, `store`, `update`, `destroy`.
8. `routes/product_routes.dart`: inject it into the `/api/v1` group in `api_routes.dart`.
9. Wire repository → service → controller in `app.dart`.
10. Add unit and integration tests.

The full walkthrough, with every file's code: [docs/adding-a-feature.md](docs/adding-a-feature.md). With Claude Code you can run `/new-resource product` to do all of this.

---

## Claude Code setup

The repo ships with configuration for [Claude Code](https://claude.com/claude-code):

| File | Purpose |
| --- | --- |
| `CLAUDE.md` | Architecture rules, conventions and known pitfalls (Relic, orm/Postgres) |
| `.mcp.json` | Dart MCP server (`dart mcp-server`): analyze, format, run tests, search pub.dev |
| `.claude/settings.json` | Allowed commands, and a hook that runs `dart format` on every edited `.dart` file |
| `.claude/skills/new-resource` | Scaffold a full CRUD resource across all layers |
| `.claude/skills/new-middleware` | Create and register a middleware |
| `.claude/skills/relic-api` | Verified Relic 2.0 API reference |
| `.claude/agents/relic-architect` | Reviews code for layering and Relic/orm mistakes (read-only) |
| `.claude/agents/api-tester` | Writes and runs unit + integration tests |
