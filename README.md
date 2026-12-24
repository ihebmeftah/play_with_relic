# play_with_relic

A team workspace app: a REST API in Dart built on the [Relic](https://docs.dartrelic.dev/) web framework, and **Taskflow**, its Flutter web client in [flutter/](flutter/).

**What it does**

- **Projects and tasks** with a kanban board, file attachments and voice notes
- **Calendar and meetings** with required and optional people
- **Inbox**: direct messages in real time, online status and last seen
- **Team**: users, departments, and permissions per user
- **Dashboard, search, and reports** to download as CSV, Word or PDF
- **Accounts**: sign-in with refresh tokens, sessions you can end remotely, profile photo

![Nine screens of Taskflow: sign in, dashboard, tasks board, project details, calendar and meetings, inbox, search, reports and team](docs/images/screenshots.png)

**How it is built:** layered **MVC**, **PostgreSQL** through [`package:orm`](https://github.com/medz/dart-orm), **Redis** for caching, rate limits and realtime, **acanthis** for validation and **freezed** for immutable data classes. Every endpoint is documented in **Swagger UI** at `/docs`.

---

## Contents

- [Documentation](#documentation)
- [Prerequisites](#prerequisites)
- [Quick start](#quick-start)
- [How a request flows](#how-a-request-flows)
- [Project structure](#project-structure)
- [Layers in detail](#layers-in-detail)
- [Middleware](#middleware)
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
| [docs/redis.md](docs/redis.md) | See what Redis holds, and run several servers or none of it |
| [flutter/README.md](flutter/README.md) | Work on the web client |
| [CLAUDE.md](CLAUDE.md) | See the architecture rules, conventions and known pitfalls in one page |

---

## Prerequisites

| Tool | Version | Needed for | Check |
| --- | --- | --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) (includes Dart) | 3.50+ (Dart 3.14.2+) | The web client; its Dart also runs the API | `flutter --version` |
| [Dart SDK](https://dart.dev/get-dart) | 3.13.7+ | The API on its own, if you don't install Flutter | `dart --version` |
| [Docker](https://docs.docker.com/get-docker/) with Compose v2 | recent | PostgreSQL, Redis and pgAdmin | `docker compose version` |
| Make | any | The `make` commands (on Windows, use WSL) | `make --version` |
| A web browser | recent | Taskflow, Swagger UI, pgAdmin | |

You don't need to install PostgreSQL or Redis: they run in Docker. These ports must be free (change them in `.env`, or `flutter/.env` for the client):

| Port | Used by |
| --- | --- |
| 8080 | API |
| 3000 | Flutter web client |
| 5432 | PostgreSQL |
| 6379 | Redis |
| 5050 | pgAdmin |

---

## Quick start

### 1. The API

```bash
cp .env.example .env    # then set JWT_SECRET and ADMIN_PASSWORD
dart pub get
make db-up              # start PostgreSQL, Redis and pgAdmin, and wait until they are healthy
make seed               # optional: demo workspace
make serve              # http://127.0.0.1:8080
```

The generated code is committed, so `make gen` is only needed after you change a model, entity or DTO.

`make seed` creates a workspace to explore, with 5 departments, 4 projects, 50 tasks and 11 meetings. Every password is `useruser`, so use it for development only:

| Account | Role |
| --- | --- |
| `admin@admin.com` | Admin: sees and does everything |
| `user1@gmail.com` to `user5@gmail.com` | Users, each with different permissions |

### 2. The web client

In a second terminal:

```bash
cd flutter
make env                # creates flutter/.env
make deps               # flutter pub get
make run                # http://localhost:3000
```

Open <http://localhost:3000> and sign in.

### Try the API from a terminal

```bash
curl http://127.0.0.1:8080/health

# Log in with a demo account and keep the token
TOKEN=$(curl -s -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@admin.com","password":"useruser"}' \
  | sed -E 's/.*"accessToken":"([^"]+)".*/\1/')

curl http://127.0.0.1:8080/api/v1/projects -H "authorization: Bearer $TOKEN"
```

Or browse every endpoint in Swagger UI: <http://127.0.0.1:8080/docs>.

**pgAdmin** is at <http://localhost:5050>. The server "play_with_relic (docker)" is already registered; its password is `DB_PASSWORD` from `.env` (default `relic`).

If PostgreSQL or Redis can't be reached, `make serve` stops with a hint instead of starting a broken server.

---

## How a request flows

![Request flow: client, global middleware, router, route middleware, controller, service, repository, then PostgreSQL, Redis and files. Errors go to errorHandler.](docs/images/request-flow.svg)

1. **Global middleware** ([app.dart](lib/src/app.dart)) logs the request, gives it an ID, handles CORS and catches errors.
2. **Router** ([api_routes.dart](lib/src/routes/api_routes.dart)) finds the handler for the method and path. Unknown routes get a 404, a wrong method a 405.
3. **Route middleware** checks the rate limit (sign-in routes), the Bearer token, then the role or permission. The account is checked on every request, so a deactivated user or an ended session is refused at once.
4. **Controller** reads the request and validates the input into a DTO. No business rules here.
5. **Service** applies the business rules, such as who may see or change a row.
6. **Repository** runs the queries and turns database rows into entities.

On the way back, the controller turns the **entity** into a **response DTO** and wraps it as `{"data": ...}`. Password hashes never appear in a response.

**Example:** `POST /api/v1/tasks` with a valid token → `authenticate` loads the account → `requirePermissions` wants `tasks.create` → `TaskController` validates the body → `TaskService` checks that the project and assignee belong to the workspace → `TaskRepository` inserts the row → 201 `{"data": {...}}`.

**Realtime:** the web client also keeps a WebSocket open (`/api/v1/inbox/ws`) for new messages, presence and session changes. Events travel through Redis, so they reach clients connected to another server.

### When something fails

Any exception on the way goes to `errorHandler`, which answers `{"error": {"status", "message", "details?"}}`:

| Exception | Status |
| --- | --- |
| `BadRequestException` (empty body, bad JSON), `FormatException` (non-integer `:id`) | 400 |
| `UnauthorizedException` (missing, invalid or expired token, wrong login), `SessionEndedException` | 401 |
| `ForbiddenException` (role or permission missing) | 403 |
| `NotFoundException` (also for another workspace's data) | 404 |
| `ConflictException` (such as a duplicate email) | 409 |
| Body too large | 413 |
| `ValidationException` (invalid input) | 422 |
| `TooManyRequestsException` (adds `Retry-After`) | 429 |
| anything else | 500 (logged, details hidden) |

### At startup

`bin/play_with_relic.dart` loads the configuration, checks PostgreSQL, applies pending migrations, creates the first admin if there is none (from `ADMIN_EMAIL` / `ADMIN_PASSWORD`), connects to Redis, then starts listening.

More: [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md).

---

## Project structure

```text
play_with_relic/
├── bin/
│   ├── play_with_relic.dart    # starts the server
│   └── seed.dart               # creates the demo workspace
├── lib/src/
│   ├── app.dart                # composition root: wires everything + global middleware
│   ├── config/                 # AppConfig, loaded from .env and the environment
│   ├── routes/                 # URL → controller, with access rules
│   ├── middleware/             # logging, request ID, CORS, errors, auth, permissions, rate limit
│   ├── controllers/            # HTTP layer (the "C" in MVC)
│   ├── services/               # business rules, framework-free
│   ├── repositories/           # data access (interface + orm implementation)
│   │   └── cached/             #   Redis-backed wrappers
│   ├── models/                 # orm @Table classes (the "M")
│   ├── entities/               # pure domain objects (freezed)
│   ├── dtos/                   # request and response shapes (the "V" of a JSON API)
│   ├── database/               # connection, generated orm client, migrations/
│   ├── realtime/               # WebSocket hub: events and presence
│   ├── docs/                   # OpenAPI spec served by Swagger UI
│   ├── seed/                   # demo data
│   └── core/                   # shared code: exceptions, http, validation, security,
│                               #   cache, messaging, redis, storage, geo, reports
├── flutter/                    # Taskflow, the web client (own README and CLAUDE.md)
├── test/
│   ├── unit/                   # no database needed
│   ├── integration/            # real HTTP server + PostgreSQL
│   └── support/                # fakes
├── docs/                       # developer guides and images
├── assets/fonts/               # fonts for PDF reports (deploy this folder with the API)
├── storage/                    # uploaded files (gitignored)
├── docker/                     # test database script, pgAdmin server list
├── docker-compose.yml          # PostgreSQL, Redis, pgAdmin
└── .env.example                # every setting (copy to .env)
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
| `rateLimit(...)` | login, register, refresh | 429 with `Retry-After` after too many attempts from one IP. |
| `authenticate(tokens, ensureActive: ...)` | every protected route | Checks `Authorization: Bearer <jwt>` and that the account and session are still active; stores them as `req.auth` and `req.account` (401 otherwise). |
| `requireRole(Role.admin)` | admin-only routes, such as department changes | 403 unless the caller is an admin. |
| `requirePermissions({...})` | users, projects, tasks, meetings, inbox | 403 unless the caller has one of the listed permissions. Admins have them all. |

Global middleware sits on an outer app that forwards everything to the router. Relic only runs `use(...)` middleware for routes that matched, so this is what makes logging, CORS and request IDs also apply to 404 and 405 responses.

Writing your own: [docs/adding-middleware.md](docs/adding-middleware.md). How the access rules work, and how to protect an endpoint: [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md).

### Request log format

```text
19:22:39.970  POST     201 Created           25.0ms  /api/v1/users                 0ccfefd6893923ee
19:22:40.030  POST     401 Unauthorized       739µs  /api/v1/users                 24661c2cd422d9b9
19:22:40.043  POST     422 Unprocessable      4.2ms  /api/v1/users                 988df515b72699b9
19:22:40.074  GET      404 Not Found          2.1ms  /api/v1/users/6               d0697ec0bb1edfbe
```

In a terminal the method is colored by verb (GET green, POST blue, PUT/PATCH cyan, DELETE red) and the status by class (2xx green, 3xx cyan, 4xx yellow, 5xx red). Durations over 500 ms are yellow, and over 1 s red. Colors turn off automatically when the output isn't a terminal; set `NO_COLOR=1` to force plain text. The last column is the `x-request-id`, so you can match a log line to a client report.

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
| `REFRESH_TTL_DAYS` | `30` | Refresh token lifetime |
| `BCRYPT_COST` | `10` | bcrypt work factor (each +1 doubles hashing time) |
| `ADMIN_EMAIL` / `ADMIN_PASSWORD` | – | First admin, created at startup when no admin exists |
| `ADMIN_NAME` | `Admin` | Name of that admin |
| `CORS_ORIGIN` | `*` | Allowed CORS origin |
| `LOG_REQUESTS` | `true` | Pretty request logging (`requestLogger()`); `NO_COLOR=1` disables colors |
| `RATE_LIMIT` | `true` | Limit sign-in attempts |
| `TRUST_PROXY` | `false` | Read the client IP from `X-Forwarded-For`; only behind a reverse proxy that sets it |
| `UPLOADS_DIR` | `storage/uploads` | Profile photos and attachments |
| `GEOIP_LOOKUP` | `true` | Show a city for each session. **Sends the client's IP to ip-api.com** |
| `REDIS_URL` | – | Redis server (`.env.example` sets the Docker one). Empty: everything in memory, one server only |
| `REDIS_PREFIX` | `pwr` | Prefix of every Redis key |
| `REDIS_PORT` | `6379` | Port of the Redis container |
| `REDIS_TEST_DB` | `15` | Redis database for integration tests (**they empty it**) |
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
  3. `make migration-draft V=14 NAME=add_x FROM=v013_add_meetings` (`FROM` = the latest migration), then review the SQL.
  4. Append the migration to `migrations/history.dart`. Never edit an applied migration.

  Full guide, including changes the ORM can't draft (NOT NULL, rename, drop) and error fixes: [docs/database-migrations.md](docs/database-migrations.md).

  A database with tables the ORM did not create (e.g. from the old drift version) fails the catalog check: run `make db-reset` (which deletes all data).
- **Connection:** `PostgresDriver` with a connection pool; transactions via `db.transaction((tx) async { ... })`.

---

## Testing

```bash
make db-up       # integration tests need PostgreSQL and Redis
make test        # all tests
make test-unit   # unit tests only, no database needed
```

- **Unit tests** (`test/unit/`) cover services with in-memory fakes, plus DTO validation, tokens, middleware, caching and configuration.
- **Integration tests** (`test/integration/`) start the real server on a random port, use the `relic_app_test` database (cleared before each test) and call the API over HTTP. `docs_api_test.dart` checks that every documented operation is a real route.
- **Web client:** `cd flutter && make test`. No API or database needed.
- Test files run one at a time (`dart_test.yaml`) because they share the test database.

---

## Packages used

### Runtime

| Package | Version | Why |
| --- | --- | --- |
| [relic](https://pub.dev/packages/relic) | ^2.1.1 | Web framework: routing, middleware, requests/responses, server |
| [orm](https://github.com/medz/dart-orm) | 6.0.0-beta.12 | ORM: model annotations, generated typed client, PostgreSQL driver, migrations (CLI `dart run orm`) |
| [freezed_annotation](https://pub.dev/packages/freezed_annotation) | ^3.1.0 | Annotations for immutable data classes |
| [json_annotation](https://pub.dev/packages/json_annotation) | ^4.12.0 | Annotations for JSON (de)serialization |
| [acanthis](https://pub.dev/packages/acanthis) | ^2.0.0 | Schema validation (Joi/Zod-style) for request bodies |
| [dotenv](https://pub.dev/packages/dotenv) | ^4.2.0 | Loads `.env` files |
| [bcrypt](https://pub.dev/packages/bcrypt) | ^1.2.2 | Password hashing |
| [dart_jsonwebtoken](https://pub.dev/packages/dart_jsonwebtoken) | ^3.4.1 | Signs and verifies JWT access tokens (HS256) |
| [dart_valkey](https://pub.dev/packages/dart_valkey) | ^0.2.0 | Redis client |
| [pdf](https://pub.dev/packages/pdf) | ^3.14.0 | PDF reports |
| [archive](https://pub.dev/packages/archive) | ^4.8.0 | Word reports (a .docx is a zip) |
| [crypto](https://pub.dev/packages/crypto) | ^3.0.8 | Hashes refresh tokens |
| [web_socket](https://pub.dev/packages/web_socket) | ^1.0.1 | WebSocket connections |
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
| `redis:7-alpine` | Cache, rate limits, realtime events |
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
| `make db-up` / `make db-down` | Start / stop PostgreSQL, Redis and pgAdmin (data kept) |
| `make db-reset` | Stop and **delete all database data** |
| `make db-psql` | Open a `psql` shell in the container |
| `make db-logs` / `make redis-logs` | Follow PostgreSQL / Redis logs |
| `make redis-cli` | Open `redis-cli` in the container |

The web client has its own commands: `cd flutter && make help`.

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
| `.claude/skills/relic-api` | Verified Relic 2.1 API reference |
| `.claude/agents/relic-architect` | Reviews code for layering and Relic/orm mistakes (read-only) |
| `.claude/agents/api-tester` | Writes and runs unit + integration tests |
