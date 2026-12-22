---
name: new-feature
description: Scaffold a new feature in the taskflow Flutter web app across every MVC layer (models, Retrofit API, repository, get_it registration, Riverpod controllers, typed route, screen, sidebar entry, tests). Use when the user asks to add a page/module/feature such as "add tasks", "build the projects page", or "integrate the users API".
---

# New feature scaffold

Reference implementation: `lib/features/auth/` (data + controllers + views) and `lib/features/health/` (read-only data). Mirror them. `xxx` = feature (snake_case), `Xxx` = PascalCase.

## 1. Contract first

Read the endpoint in the Swagger UI (`/docs`) or `../lib/src/docs/openapi_*.dart`. Note: path, auth (public / any token / admin), request body rules, response shape, error codes (`422 details` keys!).

## 2. Files (in this order)

1. `lib/features/xxx/models/xxx.dart`: `@JsonSerializable()` model, `part 'xxx.g.dart';`, `factory Xxx.fromJson`. Enums: `@JsonKey(unknownEnumValue: ...)` with an `unknown` member so new server values don't crash. Dates are `DateTime` (API sends ISO-8601 UTC).
2. `lib/features/xxx/models/xxx_requests.dart`: bodies with `@JsonSerializable(createFactory: false)`, `toJson()`, and `factory XxxRequest.fromForm(Map<String, dynamic> form)` (trim strings). Keys = API keys.
3. `lib/features/xxx/data/xxx_api.dart`: Retrofit, using the `new-endpoint` skill for each method. Wrap `{"data"}` responses as `Future<ApiResponse<T>>`.
4. `lib/features/xxx/data/xxx_repository.dart`: unwraps `.data`, wraps every call in `_guard` (→ `ApiException.from(e)`), returns models. No Riverpod, no widgets.
5. Register in `lib/app/di/injection.dart`: `..registerLazySingleton<XxxApi>(() => XxxApi(getIt<Dio>()))` and the repository.
6. `lib/features/xxx/controllers/xxx_controller.dart`:
   - repository bridge: `@Riverpod(keepAlive: true) XxxRepository xxxRepository(Ref ref) => getIt<XxxRepository>();`
   - list/detail state: `@riverpod class XxxList extends _$XxxList { Future<List<Xxx>> build() => ref.watch(xxxRepositoryProvider).list(); }`
   - mutations: one submit controller per form (`FutureOr<void> build() {}` + `Future<bool> submit(...)` with `AsyncValue.guard` and `if (!ref.mounted) return false;`), then `ref.invalidate(xxxListProvider)` on success.
7. Route in `lib/app/router/routes.dart`: add `TypedGoRoute<XxxRoute>(path: '/xxx')` to `AppShellRoute.routes` (authenticated pages) and `class XxxRoute extends GoRouteData with $XxxRoute` using `fadePage(state, const XxxScreen())`. Path params = constructor fields.
8. Sidebar: set `path: '/xxx'` on the matching `NavItem` in `lib/features/home/views/widgets/nav_items.dart` (removes the "Soon" badge).
9. `lib/features/xxx/views/xxx_screen.dart`: `ConsumerWidget`; `switch (ref.watch(xxxListProvider))`:
   - `AsyncData(:final value)` with `value.isEmpty` → `EmptyState(...)` with a CTA
   - `AsyncData` → content (responsive via `context.screenSize`)
   - `AsyncError(:final error)` → `ErrorView.fromError(error, onRetry: () => ref.invalidate(xxxListProvider))`
   - loading → `LoadingView()` (or skeleton cards)
   Forms: see the `shadcn-ui` skill and the `ServerFormErrors` mixin (`login_screen.dart`).

Run `make gen`, then `make analyze`.

## 3. Tests

- `test/unit/xxx_repository_test.dart`: fake `XxxApi` (`implements XxxApi`), cover success, 4xx → `ApiException.kind`, network error.
- `test/widget/xxx_flow_test.dart`: add a `FakeXxxRepository` to `test/support/fakes.dart`, override `xxxRepositoryProvider` (extend `pumpApp` overrides), cover: data, empty, error + retry, a submit success and a 422 field error. Also pump at `Size(390, 844)` to catch overflow.

Finish with `make check`, then hand off to the `flutter-architect` agent for review.
