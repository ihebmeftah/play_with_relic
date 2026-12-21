---
name: new-endpoint
description: Add one HTTP call to the taskflow Flutter app (Retrofit method + repository method + error mapping + test). Use when the user asks to call/integrate a single API endpoint, add a request, or wire a button to the backend.
---

# Add an endpoint call

## Retrofit method (`lib/features/<f>/data/<f>_api.dart`)

```dart
@RestApi()
abstract class TasksApi {
  factory TasksApi(Dio dio, {String? baseUrl}) = _TasksApi;

  @GET('/api/v1/tasks')
  Future<ApiResponse<List<Task>>> list(@Query('status') String? status);

  @GET('/api/v1/tasks/{id}')
  Future<ApiResponse<Task>> get(@Path('id') int id);

  @POST('/api/v1/tasks')
  Future<ApiResponse<Task>> create(@Body() CreateTaskRequest body);

  @PATCH('/api/v1/tasks/{id}')
  Future<ApiResponse<Task>> update(@Path('id') int id, @Body() UpdateTaskRequest body);

  @DELETE('/api/v1/tasks/{id}')
  Future<void> delete(@Path('id') int id); // 204, no body
}
```

- Base URL comes from `AppEnv.apiBaseUrl` via the shared Dio. Paths start with `/`.
- The token is attached automatically. For public calls add `@Extra({AuthInterceptor.authKey: false})` (see `auth_api.dart` login, `health_api.dart`).
- Responses wrapped in `{"data": ...}` → `ApiResponse<T>`. Unwrapped responses (like `/health`) → the model directly.
- Never set headers per call for auth or content type (Dio defaults handle JSON).

## Repository method

```dart
Future<Task> create(CreateTaskRequest r) => _guard(() async => (await _api.create(r)).data);
```

`_guard` converts any throw into `ApiException` (`ApiException.from`). Callers switch on `e.kind`:
`network | unauthorized | forbidden | notFound | conflict | validation (e.fieldErrors) | badRequest | server | cancelled | unknown`.

Special cases belong in the repository (example: `HealthRepository` turns a 503 into a degraded status; `AuthRepository.restoreSession` treats 401 as "signed out" but rethrows network errors).

## In the UI

- Reads: expose through an `AsyncNotifier`, render `AsyncError` with `ErrorView.fromError(..., onRetry:)`.
- Actions: submit controller + `LoadingButton(loading: state.isLoading)` + `ref.listen` → `AppToaster.apiError(error, onRetry: ...)` or `showSubmitError` for forms. Success → `toaster.success(...)` and `ref.invalidate(listProvider)`.
- Never show a blocking dialog for a failed request.

## After

1. `make gen`
2. Unit test the repository method with a fake API: success, one mapped error (e.g. 409 → `conflict`), network error.
3. `make check`
