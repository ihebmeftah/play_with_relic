---
name: new-resource
description: Scaffold a new REST resource (CRUD) across every MVC layer of this Relic project — orm model + migration, entity, DTOs, repository, service, controller, routes, tests. Use when the user asks to add a new resource/endpoint group/table/model such as "add products" or "create an orders API".
---

# New resource scaffold

Use `user` as the reference implementation and mirror it file-for-file. Replace `Xxx`/`xxx` with the resource name (singular), `xxxs` with the plural URL segment / table name.

## Files to create (in this order)

1. `lib/src/models/models.dart` — append `@Table('xxxs') final class const XxxRow({@PrimaryKey(autoIncrement: true) required final int id, ..., @Column(name: 'created_at') required final DateTime createdAt, @Column(name: 'updated_at') final DateTime? updatedAt});` (snake_case columns via `@Column(name:)`, `@Unique()`, `@References('users', onDelete: 'cascade')` for FKs).
2. `make gen-orm`, then `make migration-draft V=<next> NAME=add_xxxs FROM=<latest migration file stem>`. Review the generated `CREATE TABLE` and append `vNNN.migration` to `lib/src/database/migrations/history.dart`. Never edit an existing migration.
3. `lib/src/entities/xxx.dart` — `@freezed abstract class Xxx with _$Xxx` (part `xxx.freezed.dart` only). No JSON, no orm.
4. `lib/src/dtos/xxx/xxx_schemas.dart` — acanthis: `createXxxSchema = object({...})`, `updateXxxSchema = createXxxSchema.partial().refine(onCheck: (m) => m.isNotEmpty, ...)`.
5. `lib/src/dtos/xxx/create_xxx_dto.dart`, `update_xxx_dto.dart` — `@freezed` with `fromJson` and `factory X.validated(json) => validate(schema, json, X.fromJson)`. Update DTO fields nullable.
6. `lib/src/dtos/xxx/xxx_response_dto.dart` — `@freezed` with `fromJson` + `fromEntity` (dates `.toUtc()`).

Run `make gen` now (ORM client with `db.xxxs` + freezed/json code).

7. `lib/src/repositories/xxx_repository.dart` — `abstract interface class XxxRepository` + `OrmXxxRepository(AppDatabase)`: `_db.xxxs.create(...)` (pass `createdAt: DateTime.now()` — no DB `now()` default), `.get(id)`, `.update(id, ...)` (null → `NotFoundException`), `.delete(id) > 0`, `.where(field: eq(v)).orderBy(id: asc).all()`; `_guardUnique` catches `UniqueViolationException` → `ConflictException`; private `extension on XxxRow { Xxx toEntity() }`.
8. `lib/src/services/xxx_service.dart` — business rules; throws `NotFoundException` / `ConflictException`. **No relic or orm imports.**
9. `lib/src/controllers/xxx_controller.dart` — `index`, `show`, `store`, `update`, `destroy`, each `Future<Response> name(Request req)`. Use `XxxDto.validated(await req.readJsonObject())`, `req.pathParameters.get(idParam)`, `JsonResponse.*`, wrap payloads in `{'data': XxxResponseDto.fromEntity(x).toJson()}`.
10. `lib/src/routes/xxx_routes.dart` — `class XxxRoutes implements RouterInjectable` using `router.group('/xxxs')`, same verbs as `UserRoutes`, optional `auth` via `group.use('/', auth)`.

## Wiring

- `lib/src/routes/api_routes.dart`: add `required XxxController xxxController` and `..inject(XxxRoutes(xxxController, middleware: [authenticated, adminOnly]))` on the `/api/v1` group (or define `adminWrites = requireRole(Role.admin, only: writeMethods)` there for "anyone reads, admins write"). If rows belong to an admin, scope them in the service with `req.auth.id` like `UserService`. `XxxRoutes` takes `List<Middleware> middleware` like `UserRoutes`.
- `lib/src/app.dart`: `XxxController(XxxService(OrmXxxRepository(database)))` → pass to `buildRouter`.

## Tests

- `test/support/fake_xxx_repository.dart` (in-memory, like `fake_user_repository.dart`) + `test/unit/xxx_service_test.dart`.
- `test/integration/xxxs_api_test.dart` — copy the harness from `users_api_test.dart` (opens the test DB, `migrateDatabase` in `setUpAll`, `database.session.run('TRUNCATE xxxs RESTART IDENTITY CASCADE')` in `setUp`). Needs `make db-up`.

## Done when

`dart analyze` → "No issues found!" and `dart test` → all passed (DB running). Add the new endpoints to `lib/src/docs/openapi_spec.dart` (Swagger, `'security': _bearer` + 401/403 responses) and to `endpoint.md` (same format as the users section), then print them as a table (method, path, auth, status codes).
