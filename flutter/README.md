# Taskflow (Flutter web)

The web client of this repository's [Relic API](../README.md): projects, tasks, calendar, messages and reports for a team.

![Nine screens of Taskflow: sign in, dashboard, tasks board, project details, calendar and meetings, inbox, search, reports and team](../docs/images/screenshots.png)

## Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick start](#quick-start)
- [How it works](#how-it-works)
- [Project structure](#project-structure)
- [Configuration](#configuration)
- [Commands](#commands)
- [Testing](#testing)
- [Build for production](#build-for-production)
- [Working with Claude Code](#working-with-claude-code)

## Features

| Page | What you can do |
| --- | --- |
| **Dashboard** `/` | See task counts, what needs attention first, and the progress of open projects |
| **Tasks** `/tasks` | Drag cards on a kanban board; add files and voice notes |
| **Projects** `/projects` | Search and filter projects, open one to see its details and its own board |
| **Calendar** `/calendar` | See project dates, task due dates and meetings; schedule meetings with required and optional people |
| **Inbox** `/inbox` | Send messages, files and voice notes in real time; see who is online |
| **Team** `/team` | Manage users, their permissions and departments; deactivate an account |
| **Reports** `/reports` | Read reports on tasks, projects, team and meetings, or download them as CSV, Word or PDF |
| **Settings** `/settings` | Edit your profile, photo and password; sign out other sessions |

**Search** opens from the top bar on every page, or with ⌘K / Ctrl+K. There is a light and a dark theme, and every page works on a phone-sized screen.

People see only the pages and buttons their permissions allow. The admin can do everything.

## Prerequisites

| Tool | Version | Check |
| --- | --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) (includes Dart) | 3.50+ (Dart 3.14.2+) | `flutter --version` |
| Make | any (on Windows, use WSL) | `make --version` |
| A web browser | recent | |
| The API, running | see [its README](../README.md#quick-start) | `curl http://127.0.0.1:8080/health` |

Port 3000 must be free, or change `WEB_PORT` in `.env`.

## Quick start

```bash
# 1. The API, from the repository root (its README has the first-time setup)
make db-up
make seed      # optional: demo workspace
make serve     # http://127.0.0.1:8080

# 2. The web client, in a second terminal
cd flutter
make env       # creates .env from .env.example
make deps      # flutter pub get
make run       # then open http://localhost:3000
```

Sign in with a demo account from `make seed`: `admin@admin.com`, or `user1@gmail.com` to `user5@gmail.com` to see different permissions. The password is `useruser` for all of them. You can also create your own admin account from the sign-up page.

The generated code is committed. Run `make gen` after you change a model, an API class, a provider or a route.

## How it works

```text
View → Controller (Riverpod) → Repository → API (Retrofit) → Dio → Relic API
```

- **Sign-in:** the API returns a short-lived access token and a refresh token, both kept in secure storage. When the access token expires, the app gets a new one and repeats the request. If that is refused, it returns to the login page.
- **Realtime:** one WebSocket stays open while you are signed in. It brings new messages, who is online, and permission or session changes, and reconnects by itself.
- **Permissions:** the router and the sidebar hide pages you can't open. The API enforces the same rules, so the client is never the only check.
- **Errors never block the page:** a part that fails to load shows a retry button, and failed actions show a toast. The top bar shows whether the server is healthy.

## Project structure

```text
lib/
├── main.dart
├── app/            # startup, dependency injection, router, page guards
├── core/           # shared: network, storage, theme, form fields, media, widgets
└── features/       # one folder per feature
    ├── attachments/  auth/      calendar/  health/
    ├── home/         inbox/     projects/  reports/
    └── search/       settings/  tasks/     team/
test/
├── unit/           # repositories, models, helpers
├── widget/         # whole flows through the real router
└── support/        # fakes and pumpApp
```

Each feature follows MVC, with the folders it needs:

| Folder | Contents |
| --- | --- |
| `models/` | JSON models and request bodies |
| `data/` | The Retrofit API and the repository, which throws only `ApiException` |
| `controllers/` | Riverpod providers and notifiers |
| `views/` | Screens and their widgets |

| Purpose | Package |
| --- | --- |
| UI components | `shadcn_ui` |
| State | `flutter_riverpod` + generator |
| Navigation | `go_router` + typed routes |
| Dependency injection | `get_it` |
| HTTP | `dio` + `retrofit` |
| Realtime | `web_socket_channel` |
| Token storage | `flutter_secure_storage` |

All the rules and known pitfalls: [CLAUDE.md](CLAUDE.md).

## Configuration

Settings live in `.env` and are compiled into the app, so restart `make run` after a change.

| Key | Default | Purpose |
| --- | --- | --- |
| `APP_NAME` | `Taskflow` | Browser tab title |
| `APP_ENV` | `development` | `development`, `staging` or `production` |
| `API_BASE_URL` | `http://127.0.0.1:8080` | Address of the API, without a trailing slash |
| `API_CONNECT_TIMEOUT_MS` / `API_RECEIVE_TIMEOUT_MS` | `10000` / `15000` | Request timeouts |
| `ENABLE_HTTP_LOGS` | `true` | Log method, path and status in the browser console (not in release builds) |
| `WEB_PORT` | `3000` | Port for `make run` |

> **Never put secrets in `.env`.** Everything in a web build can be read by anyone who opens the page.

## Commands

| Command | What it does |
| --- | --- |
| `make run` | Serve the app on `WEB_PORT` for development |
| `make run-release` | Run a release build in Chrome |
| `make gen` / `make watch` | Generate code once / on every change |
| `make analyze` / `make format` | Static analysis / formatting |
| `make test` | Unit and widget tests |
| `make check` | Format, analyze and test: run it before you commit |
| `make build` | Release build into `build/web` |
| `make clean` | Remove build outputs |
| `make help` | List every command |

## Testing

`make test` needs neither the API nor a browser: repositories are tested with fake APIs, and whole flows run through the real router with fake repositories.

Code in `core/media` that talks to the browser (microphone, audio, downloads) is not compiled by the tests. After changing it, run `make build` too.

## Build for production

1. In `.env`, set `APP_ENV=production` and `API_BASE_URL` to the address of your API.
2. Run `make build` and publish the `build/web` folder on any static web host.
3. Make the host serve `index.html` for unknown paths, because the app uses normal URLs such as `/tasks`.
4. Set `CORS_ORIGIN` on the API to the address of the web app.

Use **https**: browsers only allow the microphone (voice notes) on https or localhost.

## Working with Claude Code

This folder has its own `CLAUDE.md`, `.mcp.json` (Dart MCP server) and `.claude/`. Start Claude Code inside `flutter/` to load them.

- **Skills:** `new-feature`, `new-endpoint`, `shadcn-ui`
- **Agent:** `flutter-architect`, which reviews layering, error handling, security and UI consistency
- **Hook:** formats Dart files on every edit
