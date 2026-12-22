# taskflow (Flutter web)

Advanced task-management **web-only** client for the Relic API in the repository root (`../`, contract: Swagger UI at `/docs`, spec in `../lib/src/docs/openapi_*.dart`). Flutter 3.50 / Dart 3.14.

Stack: **shadcn_ui** (UI) · **go_router + go_router_builder** (typed routes) · **get_it** (DI) · **Riverpod 3 + riverpod_generator** (state) · **dio + retrofit** (HTTP) · **json_serializable** (models) · **flutter_secure_storage** (tokens) · `.env` via `--dart-define-from-file`.

## Commands (run from `flutter/`)

- `make run`: Chrome on `WEB_PORT` (3000) with `.env`. The API must be running (`make db-up && make serve` in the repo root)
- `make gen`: code generation (json, retrofit, riverpod, go_router). Run after touching any `@JsonSerializable`, `@RestApi`, `@riverpod`/`@Riverpod`, or `@TypedGoRoute` file. `make watch` for watch mode
- `make analyze`: must print **No issues found!** (generated `*.g.dart` are excluded, so also run tests)
- `make test`: unit + widget tests (no backend needed)
- `make check`: format + analyze + test. Run it before finishing
- `make build`: release build into `build/web`

## Architecture (MVC per feature)

```text
lib/
  main.dart → app/bootstrap.dart   path URLs, DI, global error hooks, ProviderScope(retry: none)
  app/
    app.dart                       ShadApp.router, theme mode, first-open health check + toasts
    di/injection.dart              get_it: env, Logger, AppToaster, secure storage, Dio, APIs, repositories
    di/core_providers.dart         Riverpod bridges to get_it singletons (override these in tests)
    router/routes.dart             @TypedGoRoute / @TypedShellRoute classes (→ routes.g.dart)
    router/app_router.dart         GoRouter provider; refreshes on session changes
    router/auth_redirect.dart      pure guard function (unit-tested)
  core/                            feature-agnostic
    config/app_env.dart            typed .env (String.fromEnvironment)
    network/                       dio_factory, AuthInterceptor (refresh + retry), TokenRefresher, LoggingInterceptor, ApiException, ApiResponse<T>, AuthEventBus
    storage/token_storage.dart     ONLY place tokens are read/written
    feedback/app_toaster.dart      context-free toasts (shadcn Sonner)
    theme/                         AppTheme (light/dark ShadThemeData), AppColors, AppSpacing/AppRadius/Gap, context.colors/text
    layout/breakpoints.dart        ScreenSize.compact/medium/expanded
    utils/validators.dart          composable form validators (mirror API rules)
    widgets/                       reusable UI: AppLogo, LoadingButton, Pager, ErrorView/EmptyState/LoadingView, form/ (AppTextField, EmailField, PasswordField, ServerFormErrors)
  features/<feature>/
    models/        JSON models (@JsonSerializable). Requests: createFactory:false + fromForm()
    data/          <x>_api.dart (Retrofit @RestApi) + <x>_repository.dart (throws ApiException only)
    controllers/   Riverpod notifiers (@riverpod). The "C" in MVC
    views/         screens (ConsumerWidget / ConsumerStatefulWidget) + views/widgets/
```

Request flow: **View** → `ref.read(xControllerProvider.notifier).action()` → **Controller** → `ref.read(xRepositoryProvider)` → **Repository** → Retrofit **API** → Dio (+ AuthInterceptor).

## Rules

- **Layers:** views never touch repositories/APIs/Dio; controllers never import `package:shadcn_ui`/widgets; repositories never import Riverpod or Flutter UI. `core/` never imports `features/`.
- **DI split:** get_it builds infrastructure (`injection.dart`); Riverpod holds state. Bridge each repository with a `@Riverpod(keepAlive: true) XRepository xRepository(Ref ref) => getIt<XRepository>();` so tests override the provider, not get_it.
- **Errors never block the user.** Repositories convert everything to `ApiException` (`ApiException.from(e)`). Views show inline `ErrorView` (with retry) for a failed region, toasts via `AppToaster` for action results. No blocking dialogs or full-screen spinners for actions. Disable only the button that is submitting (`LoadingButton(loading: ...)`).
- **Forms:** `ShadForm` + `AppTextField`/`EmailField`/`PasswordField`; field `id` = API JSON key. Validate with `Validators.*` (keep in sync with the API's request schemas, `../lib/src/dtos/*/*_schemas.dart`). Map server errors with the `ServerFormErrors` mixin: `ShadForm(onChanged: clearServerErrors)`, call `clearServerErrors()` before `saveAndValidate()`, `showSubmitError(error, ...)` on failure. A field error set by the server sticks until cleared, and until then the form can never re-submit.
- **Submit pattern:** a per-form `@riverpod` controller with `FutureOr<void> build() {}` and `Future<bool> submit(...)` using `AsyncValue.guard`, checking `ref.mounted` after awaits. The view `ref.listen`s for `AsyncError` → `showSubmitError`.
- **Navigation:** typed routes only (`const HomeRoute().go(context)`), no string paths. Sign-in/out never navigates manually: update `SessionController`, and `authRedirect` moves the user. New authenticated pages go under `AppShellRoute` in `routes.dart` and get a `NavItem.path` in `nav_items.dart`.
- **Security:** tokens only via `TokenStorage` (secure storage). Never log headers/bodies (LoggingInterceptor logs method/path/status only). Never put secrets in `.env`: it is compiled into public JS. Requests that must not carry the token: `@Extra({AuthInterceptor.authKey: false})`.
- **UI:** shadcn widgets first (`ShadButton`, `ShadCard`, `ShadInputFormField`, `ShadBadge`, `ShadPopover`, `ShadTooltip`, `ShadSheet`, `ShadSonner` toasts). Colors from `context.colors` (+ `.success/.warning/.info`), text from `context.text`, spacing from `AppSpacing`/`Gap`, radii from `AppRadius`. No hard-coded colors outside `core/theme/`. Icons: `LucideIcons`. Every screen must render without overflow at 390px wide (there is a widget test for it).
- **Imports:** `shadcn_ui` does NOT re-export Flutter widgets: also import `package:flutter/widgets.dart`. Material lives in `package:material_ui/material_ui.dart` in this Flutter version (avoid it; use shadcn).
- **Generated files** (`*.g.dart`) are never edited by hand.
- **Tests:** every repository → unit test with a fake API (`test/support/fakes.dart`); every screen/flow → widget test through `pumpApp` (full router). Use `settle()`, not `pumpAndSettle` (repeating animations), and `drainToasts()` at the end of tests that show toasts.
- New feature → `new-feature` skill. New endpoint → `new-endpoint` skill. shadcn API questions → `shadcn-ui` skill. Review → `flutter-architect` agent.

## Backend facts that shape the client

- Envelope: success `{"data": ...}` (use `ApiResponse<T>`), error `{"error": {status, message, details?}}` (parsed by `ApiException`). `/health` has no envelope; its 503 carries the status in `error.details`.
- Auth: login/register/refresh return `accessToken` (`expiresIn` s, short) + `refreshToken` (single-use, rotated, `refreshExpiresIn` s, default 30 days) + `user`. `POST /api/v1/auth/register` is public and creates an admin.
- Refresh flow: `core/network/token_refresher.dart` is the **only** caller of `POST /auth/refresh` (bare Dio, no auth interceptor) and shares one in-flight call, because a second refresh with the same token would fail (rotation). `AuthInterceptor.onError`: 401 on a request that carried a token → refresh → retry once; refresh rejected (any HTTP response) or retry 401 → `AuthEvent.sessionExpired` → logout; refresh unreachable → error only, session kept. `AuthRepository.restoreSession` refreshes on app start (the response carries the user). `logout()` clears locally and calls `POST /auth/logout` in the background.
- Dashboard (`features/home`, `/`, both roles): `GET /api/v1/dashboard?today=YYYY-MM-DD` (local day, `DashboardRepository.load`) → `Dashboard` (counters, `focus` tasks, `activeProjects` with progress, `team` only for admins/`users.*`; `scope.tasks = assigned` → "My tasks" + `InfoNote`). `dashboardProvider` (auto-dispose) watches `accessProvider` and re-runs every `dashboardRefreshInterval` (1 min) via a `Timer` + `invalidateSelf`; actions started on the dashboard (`openTaskFromDashboard`, New project) `ref.invalidate(dashboardProvider)` when their dialog closes. Buttons follow `tasks.create` / `projects.create`; focus rows open the task dialog only with `tasks.update|delete`. Tests: `pumpApp(dashboard: FakeDashboardRepository(value: dashboard(...)))`.
- Team (`features/team`, `/team?tab=users|departments`; admin, or a member with any `users.*`, who gets the users tab only): users (paginated `PagedResponse<T>` in `core/network/paged_response.dart`, page size `TeamRepository.pageSize`) and departments CRUD. Request bodies are hand-written (`team_requests.dart`) because `departmentId`/`description` are sent as `null` to clear; the select uses `noDepartment` (0) for "none". Mutation controllers that views only `ref.read` must also be `ref.watch`ed, or auto-dispose kills them mid-call (see `teamDeleteControllerProvider`).
- Projects (`features/projects`, `/projects`, both roles): paginated (`ProjectsRepository.pageSize`) card grid with debounced search + status/priority filters (`ProjectFilter`, value-equal so it can key the `projectsProvider` family). `ProjectRequest` always sends every key (so `null` clears on edit) and dates as `YYYY-MM-DD`; enums carry an `unknown` fallback. The dialog reads departments and the lead picker (`leadOptionsProvider` → `TeamRepository.allMembers()`, ≤ 100) from the team feature. `Pager` (core/widgets) is shared with the team users tab.
- Project details (`/projects/:id`, `ProjectDetailRoute`; the card's tap opens it): `projectDetailProvider(id)` + that project's task board. A 404 shows "Project not found". `NavItem.matches` selects a nav item for its sub-paths too.
- Tasks (`features/tasks`, `/tasks`, both roles): kanban board `TaskBoardView(filter: TaskFilter(...))` with one column per `TaskStatus.columns`; used by the Tasks page (scope: all / without project / one project) and the project details page. `GET /tasks` is not paginated. Drag and drop (`Draggable`, `LongPressDraggable` on compact screens so swipes still scroll) calls `TaskBoard.move`: optimistic, `PATCH {status}` only (`TaskMoveRequest`), reverts the card + toasts on error. `TaskRequest` always sends every key; `projectId` `null` = standalone task. The form's project picker is `projectOptionsProvider` (`ProjectsRepository.allProjects()`, ≤ 100); assignees reuse `leadOptionsProvider`. Deleting a project deletes its tasks (server cascade).
- Inbox (`features/inbox`, `/inbox?contact=user:5`, both roles, members need `inbox`): conversation list + thread (side by side ≥ 760px, otherwise list or thread with back). Realtime client `data/inbox_socket.dart` (`InboxSocket`, get_it singleton): first frame `{type: auth, token}` from `TokenStorage` (never in the URL), backoff reconnect, close 4401 → one `TokenRefresher.refresh()` → reconnect, rejected refresh → stop. `InboxConnection` (keepAlive) runs it while signed in. `InboxUnread` (sidebar `NavBadge.inboxUnread` + phone menu dot), `InboxConversations` and `InboxThread(contact)` apply socket events and refetch after a reconnect (events may have been missed). `InboxThread` marks the contact's messages seen when it opens and as they arrive; badges drop when the server's `read` event comes back. Tests override `inboxSocketProvider` with `FakeInboxSocket` (`emit(...)`) and `inboxRepositoryProvider` with `FakeInboxRepository`. Retrofit can't return a raw `Map<String, dynamic>`: give the response a class with `fromJson` (`MessagePage`).
- Presence & deactivation: `TeamMember`/`Contact` carry `isActive`, `lastSeenAt`, `online` (as loaded). Live changes come as `PresenceUpdate` socket events into `InboxPresence` (keepAlive, `Map<AccountRef, Presence>`, cleared after a reconnect); views combine both with `presenceOf(live, ref, online:, lastSeenAt:)`. UI: `core/widgets/presence.dart` (`OnlineBadge` dot, `PresenceText` "Online / Last seen 5 min ago / Never signed in / Deactivated"), `TimeAgoText` re-renders every 30 s (`core/utils/time_ago.dart`). Team users tab: activate/deactivate button (`MemberStatusController`, `PATCH {isActive}` via `MemberStatusRequest`; deactivate asks first). A deactivated contact's thread has no composer. Socket close **4403** (or a `deactivated` frame) → one `AccountDeactivated` event, no reconnect; `InboxConnection` then signs out and toasts.
- Settings (`features/settings`, `/settings?tab=profile|password|sessions`, **both roles**; sidebar + user menu): `PATCH /auth/me {name, email}` → `SessionController.updated(user)`; `POST /auth/me/password {currentPassword, newPassword}` (204, server signs out every other session); photo `PUT /auth/me/avatar` multipart `file` (PNG/JPEG/WebP/GIF ≤ 2 MiB, checked client-side by `PickedImage.problem` before any request) / `DELETE /auth/me/avatar`. `User.avatarUrl` is a path on the API: render via `user.avatarUri(env.apiBaseUrl)` (`UserAvatar` falls back to initials). File dialog behind `ImageFilePicker` (`file_picker`; tests: `FakeImagePicker`). Sessions: `GET /auth/sessions` (current first, `online` = socket open, `device {label, type}`, `location`, `ipAddress`), `DELETE /auth/sessions/:id` (400 for the current one), `DELETE /auth/sessions` (all others → `{revoked}`). Socket: `sessions` frame → `SessionsChanged` (list refetches; `created` → "New sign-in" toast in `InboxConnection`); `sessionRevoked` + close **4410** → one `SessionRevoked` event, no reconnect, `InboxConnection` signs out. `AvatarController` resets to `idle` before an `AsyncError` (Riverpod 3 keeps the previous value on error). Tests override `settingsRepositoryProvider` (`FakeSettingsRepository`) and `imageFilePickerProvider`.
- Permissions (`features/auth/models/permission.dart`): a member's `User.permissions` / `TeamMember.permissions` are API keys (`projects.viewAll|create|update|delete`, `tasks.*` same, `users.view|create|update|delete`, `inbox`; new members get `inbox`); an admin can everything. Check with `user.can(Permission.x)` (unknown keys ignored), `canSeeTeam`, `canOpen(path)`. `authRedirect` sends pages `canOpen` refuses to `/` and the sidebar hides them (`NavItem.visibleTo`). Without `viewAll` the API returns only the member's projects (lead or has tasks in) / tasks (assigned): show `InfoNote`. Write buttons, the board's "+", drag (`tasks.update`) and opening a card (update or delete) follow the permission; members never get edit/delete on their own Team row (403), nor the Departments tab (admin writes). Only the admin sends `permissions` (`Create/UpdateMemberRequest.fromForm(form, permissions:)`, checkboxes in the member dialog); a member sending it gets 403. Socket `account` frame → `AccountChanged` → `InboxConnection` calls `SessionController.refreshProfile()`. Permission-filtered providers `ref.watch(accessProvider)` (value-equal `User.accessKey`) so they refetch; inbox providers load nothing without `inbox` (`inboxEnabledProvider`). Test users: `memberUser(permissions: [...])`.
- Avatars of other people: `TeamMember.avatarUrl` / `Contact.avatarUrl` (API paths) render through `ContactAvatar(avatarUrl:)` (inbox + team list), resolved with `apiUrl(env.apiBaseUrl, path)` (`core/utils/api_url.dart`), initials on null/error.
- CORS: the API allows `*` by default. If `CORS_ORIGIN` is pinned, use `http://localhost:3000` (`WEB_PORT`).

## Gotchas (verified)

- Riverpod 3 retries failed providers by default; disabled globally in `bootstrap.dart` (`retry: _noRetry`) and in tests.
- `ShadApp` puts `ShadToaster` + `ShadSonner` above the router's navigator, so `AppToaster` uses `rootNavigatorKey` (also given to `GoRouter`).
- `ShadButton`: to fill width with a custom child row use `expands: true` (don't wrap the child in `Expanded`).
- go_router_builder 4: route classes are `class XRoute extends GoRouteData with $XRoute`; shell routes `extends ShellRouteData` (no mixin).
- build_runner 2.17 removed `--delete-conflicting-outputs`.
