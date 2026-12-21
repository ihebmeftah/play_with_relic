# Taskflow (Flutter web)

The web client for the Relic API in this repository: an advanced task-management app. The first version covers authentication, server health and the dashboard shell. Task features build on top of that.

## Quick start

```bash
# 1. Backend (repository root)
make db-up && make serve            # API on http://127.0.0.1:8080

# 2. Frontend
cd flutter
make env                            # creates .env from .env.example
flutter pub get
make gen                            # code generation
make run                            # Chrome on http://localhost:3000
```

Sign in with the admin account from the backend `.env` (`ADMIN_EMAIL` / `ADMIN_PASSWORD`).

## What happens

1. **First open:** the app calls `GET /health`. If the server is offline or degraded, a toast appears with a retry, and the top bar shows a status dot. The app stays usable.
2. **Session restore:** a stored token (in `flutter_secure_storage`) is checked locally for expiry, then confirmed with `GET /api/v1/auth/me`. A rejected token sends you to login. A network error shows a retry screen and keeps the token.
3. **Login:** `POST /api/v1/auth/login` stores the access token and its expiry, then the router moves you to the dashboard (or to the page you originally asked for).
4. **Register:** `POST /api/v1/auth/register`, then automatic sign-in. The current backend allows this only with an **admin** token, so for signed-out visitors the screen explains that sign-up is invite-only.
5. **Session expiry:** any 401 on an authenticated call signs you out with a "Session expired" toast.

## Configuration (`.env`)

| Key | Default | Purpose |
| --- | --- | --- |
| `APP_NAME` | `Taskflow` | Browser tab title |
| `APP_ENV` | `development` | `development` / `staging` / `production` |
| `API_BASE_URL` | `http://127.0.0.1:8080` | Relic API base URL (no trailing slash) |
| `API_CONNECT_TIMEOUT_MS` / `API_RECEIVE_TIMEOUT_MS` | `10000` / `15000` | Dio timeouts |
| `ENABLE_HTTP_LOGS` | `true` | Console log of method/path/status (debug builds only) |
| `WEB_PORT` | `3000` | Port for `make run` |

Values are compiled in with `--dart-define-from-file=.env`. **Everything in a web build is public**, so put configuration there, never secrets. Per-user secrets (tokens) are stored at runtime in secure storage (encrypted with WebCrypto in the browser).

## Project layout

MVC per feature (`models/`, `data/`, `controllers/`, `views/`) on top of a shared `core/` (network, storage, theme, reusable widgets) and `app/` (DI, router, bootstrap). Details and rules: [CLAUDE.md](CLAUDE.md).

## Commands

| Command | What it does |
| --- | --- |
| `make run` | Run in Chrome with `.env` |
| `make gen` / `make watch` | Code generation (json_serializable, retrofit, riverpod, go_router) |
| `make analyze` | Static analysis |
| `make test` | Unit + widget tests (no backend needed) |
| `make check` | Format + analyze + test |
| `make build` | Release build into `build/web` |

## Working with Claude Code

`flutter/` has its own `CLAUDE.md`, `.mcp.json` (Dart MCP server: analyzer, hot reload, widget inspector, pub.dev search) and `.claude/`:

- skills: `new-feature` (full MVC slice), `new-endpoint` (one API call), `shadcn-ui` (verified component and theme reference)
- agent: `flutter-architect` (reviews layering, error UX, security, UI consistency)
- a hook that formats Dart files on every edit

Start Claude Code inside `flutter/` to load them.
