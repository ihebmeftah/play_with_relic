---
name: new-resource
description: Scaffold a new REST resource (CRUD) across every MVC layer of this Relic project — drift table, entity, DTOs, repository, service, controller, routes, tests. Use when the user asks to add a new resource/endpoint group/table/model such as "add products" or "create an orders API".
---

# New resource scaffold

Use `user` as the reference implementation and mirror it file-for-file. Replace `Xxx`/`xxx` with the resource name (singular), `xxxs` with the plural URL segment / table name.

## Files to create (in this order)

1. `lib/src/models/xxxs_table.dart` — drift table: `@DataClassName('XxxRow') class Xxxs extends Table`. `integer().autoIncrement()()` id; timestamps as `customType(PgTypes.timestampWithTimezone).withDefault(now())()` (never `dateTime()`).
2. `lib/src/database/app_database.dart` — add `Xxxs` to `@DriftDatabase(tables: [...])`. If the DB already has data: bump `schemaVersion` and add `if (from < N) await m.createTable(xxxs);` in `onUpgrade`.
3. `lib/src/entities/xxx.dart` — `@freezed abstract class Xxx with _$Xxx` (part `xxx.freezed.dart` only). No JSON, no drift.
4. `lib/src/dtos/xxx/xxx_schemas.dart` — acanthis: `createXxxSchema = object({...})`, `updateXxxSchema = createXxxSchema.partial().refine(onCheck: (m) => m.isNotEmpty, ...)`.
5. `lib/src/dtos/xxx/create_xxx_dto.dart`, `update_xxx_dto.dart` — `@freezed` with `fromJson` and `factory X.validated(json) => validate(schema, json, X.fromJson)`. Update DTO fields nullable.
6. `lib/src/dtos/xxx/xxx_response_dto.dart` — `@freezed` with `fromJson` + `fromEntity` (dates `.toUtc()`).

Run `make gen` now (generates `XxxRow`, `XxxsCompanion`, freezed/json code).

7. `lib/src/repositories/xxx_repository.dart` — `abstract interface class XxxRepository` + `DriftXxxRepository(AppDatabase)`: `select/into/update/delete` on `_db.xxxs`, `insertReturning` / `writeReturning`, `_guardUnique` for `23505` → `ConflictException`, private `extension on XxxRow { Xxx toEntity() }` (`PgDateTime.dateTime`).
8. `lib/src/services/xxx_service.dart` — business rules; throws `NotFoundException` / `ConflictException`. **No relic or drift imports.**
9. `lib/src/controllers/xxx_controller.dart` — `index`, `show`, `store`, `update`, `destroy`, each `Future<Response> name(Request req)`. Use `XxxDto.validated(await req.readJsonObject())`, `req.pathParameters.get(idParam)`, `JsonResponse.*`, wrap payloads in `{'data': XxxResponseDto.fromEntity(x).toJson()}`.
10. `lib/src/routes/xxx_routes.dart` — `class XxxRoutes implements RouterInjectable` using `router.group('/xxxs')`, same verbs as `UserRoutes`, optional `auth` via `group.use('/', auth)`.

## Wiring

- `lib/src/routes/api_routes.dart`: add `required XxxController xxxController` and `.inject(XxxRoutes(xxxController, auth: apiKeyAuth(config.apiKey)))` on the `/api/v1` group.
- `lib/src/app.dart`: `XxxController(XxxService(DriftXxxRepository(database)))` → pass to `buildRouter`.

## Tests

- `test/support/fake_xxx_repository.dart` (in-memory, like `fake_user_repository.dart`) + `test/unit/xxx_service_test.dart`.
- `test/integration/xxxs_api_test.dart` — copy the harness from `users_api_test.dart` (opens the test DB, `database.delete(database.xxxs).go()` in `setUp`). Needs `make db-up`.

## Done when

`dart analyze` → "No issues found!" and `dart test` → all passed (DB running). Then print the new endpoints as a table (method, path, auth, status codes).
