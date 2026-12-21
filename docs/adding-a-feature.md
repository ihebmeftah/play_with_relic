# Adding a new feature (endpoint group), file by file

This guide adds a complete REST resource to the API, from the database table to the `.http` file. The worked example is **products** (`/api/v1/products`). For your own feature, replace `product` / `Product` / `products` with your resource name (singular, PascalCase, plural).

Every snippet below comes from a real dry run: it compiles, `dart analyze` is clean, and the tests pass.

## Overview

| # | File | Layer | What it does |
| --- | --- | --- | --- |
| 1 | `lib/src/models/models.dart` | Model | Declares the table (`ProductRow`) |
| 2 | `make gen-orm` | — | Generates `db.products` |
| 3 | `lib/src/database/migrations/v003_add_products.dart` + `history.dart` | Migration | Creates the table in Postgres |
| 4 | `lib/src/entities/product.dart` | Entity | Pure domain object |
| 5 | `lib/src/dtos/product/product_schemas.dart` | DTO | Validation rules (acanthis) |
| 6 | `lib/src/dtos/product/create_product_dto.dart` | DTO | POST body |
| 7 | `lib/src/dtos/product/update_product_dto.dart` | DTO | PUT/PATCH body |
| 8 | `lib/src/dtos/product/product_response_dto.dart` | DTO | JSON returned to clients |
| 9 | `make gen` | — | Generates freezed/json code |
| 10 | `lib/src/repositories/product_repository.dart` | Repository | Database queries → entities |
| 11 | `lib/src/services/product_service.dart` | Service | Business rules |
| 12 | `lib/src/controllers/product_controller.dart` | Controller | HTTP → service → JSON |
| 13 | `lib/src/routes/product_routes.dart` | Routes | URL + method → controller |
| 14 | `lib/src/routes/api_routes.dart` | Routes | Mounts the routes under `/api/v1` with auth |
| 15 | `lib/src/app.dart` | Composition root | Builds repository → service → controller |
| 16 | `test/support/fake_product_repository.dart` | Test | In-memory repository |
| 17 | `test/unit/product_service_test.dart` | Test | Service + validation tests |
| 18 | `test/integration/products_api_test.dart` | Test | Real HTTP + real Postgres |
| 19 | `http/07-products.http` | Manual testing | REST Client requests |
| 20 | `endpoint.md` | Docs | Documents the endpoints |
| 21 | Run the checks | — | analyze, test, serve |

The dependency rule: each layer only imports the layers **below** it (routes → controllers → services → repositories → models/entities). Services, entities and DTOs never import `package:relic` or `package:orm`.

---

## 1. Model: `lib/src/models/models.dart`

Append a `@Table` class to the existing file. Name it `XxxRow` so it never clashes with the entity.

```dart
/// `products` table.
@Table('products')
final class const ProductRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  @Unique() required final String sku,
  @Column(name: 'price_cents') required final int priceCents,
  required final int stock,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,
});
```

Rules:

- Exactly one primary key: `@PrimaryKey(autoIncrement: true) required final int id`.
- Use snake_case column names with `@Column(name: 'price_cents')`.
- `@Unique()` for unique columns. For a foreign key: `@References('users', onDelete: 'cascade')`.
- Nullable column = nullable Dart type (`DateTime? updatedAt`).
- There is no `now()` default. `createdAt` is set by the repository (step 10).

## 2. Generate the ORM client

```bash
make gen-orm
```

This rewrites `lib/src/database/app_database.db.dart` and `app_database.snapshot.dart`, and adds `db.products` with `create`, `get`, `update`, `delete`, `where`, `orderBy`, `all` and so on. Never edit these two files by hand.

## 3. Migration: `lib/src/database/migrations/`

Draft the migration from the previous one to the new snapshot. `V` is the next version number and `FROM` is the newest file in `migrations/` (without `.dart`):

```bash
make migration-draft V=3 NAME=add_products FROM=v002_add_auth_to_users
```

This creates `migrations/v003_add_products.dart`. Open it and **review the SQL**:

```dart
final migration = Migration(
  version: 3,
  name: "add_products",
  engine: Engine.postgresql,
  steps: [
    "CREATE TABLE \"products\" (\"id\" BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL, \"name\" TEXT NOT NULL, \"sku\" TEXT NOT NULL UNIQUE, \"price_cents\" BIGINT NOT NULL, \"stock\" BIGINT NOT NULL, \"created_at\" TIMESTAMPTZ NOT NULL, \"updated_at\" TIMESTAMPTZ)",
  ],
  snapshot: frozenSchema,
  reviewedFingerprint:
      "256a0aca23234a8c6112f02606ac5016bdfa58303d119063abc02ae5eaf95bf5",
);
```

Then register it in `lib/src/database/migrations/history.dart`:

```dart
import 'package:orm/database.dart';
import 'package:orm/migration.dart';

import 'v001_initial.dart' as v001;
import 'v002_add_auth_to_users.dart' as v002;
import 'v003_add_products.dart' as v003;

/// Ordered, append-only migration history (PostgreSQL).
///
/// After changing `models/models.dart` + `make gen-orm`, draft the next step
/// with `make migration-draft V=2 NAME=add_x FROM=v001_initial`, review it,
/// and append it here. Never edit a migration that has already been applied.
final history = MigrationHistory(
  engine: Engine.postgresql,
  migrations: [v001.migration, v002.migration, v003.migration],
);
```

The migration runs automatically the next time the server starts (and in the integration tests). Never edit a migration after it has been applied. Make a new one instead. Renames, drops, type changes and new NOT NULL columns without a default on an existing table are not drafted automatically; write that migration by hand (see `v002_add_auth_to_users.dart` for an example).

## 4. Entity: `lib/src/entities/product.dart`

The pure domain object. No JSON, no database.

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

/// Domain entity for a product. No JSON, no storage concerns.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Product;
}
```

## 5. Validation schemas: `lib/src/dtos/product/product_schemas.dart`

Validation rules with acanthis. Useful types: `string()`, `integer()`, `number()`, `boolean()`, with checks like `.min()`, `.max()`, `.gte()`, `.email()`, `.refine(...)` and transforms like `.toUpperCase()` or `.transform(...)`.

```dart
import 'package:acanthis/acanthis.dart';

/// Acanthis schemas for product payloads. Unknown keys are stripped.
final productNameSchema = string()
    .max(200)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Name must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

final productSkuSchema = string().min(1).max(64).toUpperCase();

final createProductSchema = object({
  'name': productNameSchema,
  'sku': productSkuSchema,
  'priceCents': integer().gte(0),
  'stock': integer().gte(0),
});

/// PATCH semantics: every field optional, but at least one required.
final updateProductSchema = createProductSchema.partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: name, sku, priceCents, stock',
  name: 'notEmpty',
);
```

- Unknown keys are stripped automatically.
- `.partial()` makes every field optional (PATCH).
- An optional key on create: `object({...}).optionals(['description'])`. Note that `nullable()` alone still means *required*.

## 6. Create DTO: `lib/src/dtos/product/create_product_dto.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'product_schemas.dart';

part 'create_product_dto.freezed.dart';
part 'create_product_dto.g.dart';

/// Input DTO for `POST /api/v1/products`.
@freezed
abstract class CreateProductDto with _$CreateProductDto {
  const factory CreateProductDto({
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
  }) = _CreateProductDto;

  /// Raw mapping only — no validation. Use [CreateProductDto.validated].
  factory CreateProductDto.fromJson(Map<String, dynamic> json) =>
      _$CreateProductDtoFromJson(json);

  /// Validates against [createProductSchema]; throws `ValidationException`.
  factory CreateProductDto.validated(Map<String, dynamic> json) =>
      validate(createProductSchema, json, CreateProductDto.fromJson);
}
```

## 7. Update DTO: `lib/src/dtos/product/update_product_dto.dart`

The same fields, all nullable.

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'product_schemas.dart';

part 'update_product_dto.freezed.dart';
part 'update_product_dto.g.dart';

/// Input DTO for `PUT/PATCH /api/v1/products/:id`. All fields optional.
@freezed
abstract class UpdateProductDto with _$UpdateProductDto {
  const factory UpdateProductDto({
    String? name,
    String? sku,
    int? priceCents,
    int? stock,
  }) = _UpdateProductDto;

  factory UpdateProductDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateProductDtoFromJson(json);

  /// Validates against [updateProductSchema]; throws `ValidationException`.
  factory UpdateProductDto.validated(Map<String, dynamic> json) =>
      validate(updateProductSchema, json, UpdateProductDto.fromJson);
}
```

## 8. Response DTO: `lib/src/dtos/product/product_response_dto.dart`

The public JSON shape. This is the only thing a controller returns, never the entity.

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/product.dart';

part 'product_response_dto.freezed.dart';
part 'product_response_dto.g.dart';

/// Output DTO: the public JSON shape of a [Product].
@freezed
abstract class ProductResponseDto with _$ProductResponseDto {
  const factory ProductResponseDto({
    required int id,
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _ProductResponseDto;

  factory ProductResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProductResponseDtoFromJson(json);

  factory ProductResponseDto.fromEntity(Product p) => ProductResponseDto(
    id: p.id,
    name: p.name,
    sku: p.sku,
    priceCents: p.priceCents,
    stock: p.stock,
    createdAt: p.createdAt.toUtc(),
    updatedAt: p.updatedAt?.toUtc(),
  );
}
```

## 9. Generate freezed/json code

```bash
make gen
```

This creates the `*.freezed.dart` and `*.g.dart` files for steps 4–8 (it also re-runs `gen-orm`). Red errors in your editor before this step are normal.

## 10. Repository: `lib/src/repositories/product_repository.dart`

An interface (used by the service and the fake) plus the ORM implementation. It converts `ProductRow` → `Product`, and converts a Postgres unique violation into a 409.

```dart
import 'package:orm/postgres.dart' show UniqueViolationException;
import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/product.dart';
import '../models/models.dart';

/// Data-access contract for products.
abstract interface class ProductRepository {
  Future<List<Product>> findAll();
  Future<Product?> findById(int id);
  Future<Product?> findBySku(String sku);
  Future<Product> create({
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
  });
  Future<Product> update(Product product);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmProductRepository implements ProductRepository {
  OrmProductRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Product>> findAll() async {
    final rows = await _db.products.orderBy(id: asc).all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<Product?> findById(int id) async =>
      (await _db.products.get(id))?.toEntity();

  @override
  Future<Product?> findBySku(String sku) async {
    final rows = await _db.products.where(sku: eq(sku)).limit(1).all();
    return rows.isEmpty ? null : rows.single.toEntity();
  }

  @override
  Future<Product> create({
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
  }) => _guardUnique(() async {
    final row = await _db.products.create(
      name: name,
      sku: sku,
      priceCents: priceCents,
      stock: stock,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  });

  @override
  Future<Product> update(Product product) => _guardUnique(() async {
    final row = await _db.products.update(
      product.id,
      name: product.name,
      sku: product.sku,
      priceCents: product.priceCents,
      stock: product.stock,
      updatedAt: product.updatedAt ?? DateTime.now(),
    );
    if (row == null) throw NotFoundException('Product ${product.id} not found');
    return row.toEntity();
  });

  @override
  Future<bool> delete(int id) async => await _db.products.delete(id) > 0;

  /// Unique violation (race between check and insert) → 409, not 500.
  Future<T> _guardUnique<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UniqueViolationException {
      throw const ConflictException('SKU is already in use');
    }
  }
}

extension on ProductRow {
  Product toEntity() => Product(
    id: id,
    name: name,
    sku: sku,
    priceCents: priceCents,
    stock: stock,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
```

## 11. Service: `lib/src/services/product_service.dart`

Business rules only. Throw `AppException` subclasses (`NotFoundException` → 404, `ConflictException` → 409); the error middleware turns them into JSON.

```dart
import '../core/exceptions/app_exception.dart';
import '../dtos/product/create_product_dto.dart';
import '../dtos/product/update_product_dto.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Business logic for products. Knows nothing about HTTP or the database.
class ProductService {
  ProductService(this._repository);

  final ProductRepository _repository;

  Future<List<Product>> list() => _repository.findAll();

  Future<Product> getById(int id) async =>
      await _repository.findById(id) ??
      (throw NotFoundException('Product $id not found'));

  Future<Product> create(CreateProductDto dto) async {
    if (await _repository.findBySku(dto.sku) != null) {
      throw ConflictException('SKU ${dto.sku} is already in use');
    }
    return _repository.create(
      name: dto.name,
      sku: dto.sku,
      priceCents: dto.priceCents,
      stock: dto.stock,
    );
  }

  Future<Product> update(int id, UpdateProductDto dto) async {
    final existing = await getById(id);
    if (dto.sku != null && dto.sku != existing.sku) {
      if (await _repository.findBySku(dto.sku!) != null) {
        throw ConflictException('SKU ${dto.sku} is already in use');
      }
    }
    return _repository.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        sku: dto.sku ?? existing.sku,
        priceCents: dto.priceCents ?? existing.priceCents,
        stock: dto.stock ?? existing.stock,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> delete(int id) async {
    if (!await _repository.delete(id)) {
      throw NotFoundException('Product $id not found');
    }
  }
}
```

## 12. Controller: `lib/src/controllers/product_controller.dart`

HTTP only: read the body with `req.readJsonObject()`, validate with `XxxDto.validated(...)` (never `fromJson`), call the service, and return `JsonResponse` with `{'data': ...}`.

```dart
import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/product/create_product_dto.dart';
import '../dtos/product/product_response_dto.dart';
import '../dtos/product/update_product_dto.dart';
import '../services/product_service.dart';

/// HTTP layer for products: parse request → call service → render DTO.
class ProductController {
  ProductController(this._service);

  final ProductService _service;

  /// GET /api/v1/products
  Future<Response> index(Request req) async {
    final products = await _service.list();
    return JsonResponse.ok({
      'data': products
          .map((p) => ProductResponseDto.fromEntity(p).toJson())
          .toList(),
    });
  }

  /// GET /api/v1/products/:id
  Future<Response> show(Request req) async {
    final product = await _service.getById(req.pathParameters.get(idParam));
    return JsonResponse.ok({
      'data': ProductResponseDto.fromEntity(product).toJson(),
    });
  }

  /// POST /api/v1/products
  Future<Response> store(Request req) async {
    final dto = CreateProductDto.validated(await req.readJsonObject());
    final product = await _service.create(dto);
    return JsonResponse.created({
      'data': ProductResponseDto.fromEntity(product).toJson(),
    });
  }

  /// PUT/PATCH /api/v1/products/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateProductDto.validated(await req.readJsonObject());
    final product = await _service.update(id, dto);
    return JsonResponse.ok({
      'data': ProductResponseDto.fromEntity(product).toJson(),
    });
  }

  /// DELETE /api/v1/products/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }
}
```

## 13. Routes: `lib/src/routes/product_routes.dart`

```dart
import 'package:relic/relic.dart';

import '../controllers/product_controller.dart';

/// Mounts the product resource under `/products`.
class ProductRoutes implements RouterInjectable {
  ProductRoutes(this._controller, {this.middleware = const []});

  final ProductController _controller;

  /// Middleware scoped to this resource, outermost first
  /// (e.g. `[authenticated, adminWrites]`).
  final List<Middleware> middleware;

  @override
  void injectIn(RelicRouter router) {
    final products = router.group('/products')
      ..get('/', _controller.index)
      ..post('/', _controller.store)
      ..get('/:id', _controller.show)
      ..anyOf({Method.put, Method.patch}, '/:id', _controller.update)
      ..delete('/:id', _controller.destroy);

    for (final m in middleware) {
      products.use('/', m);
    }
  }
}
```

The routes take a `middleware` list (applied outermost first), the same as `UserRoutes`. `idParam` (from `core/http/path_params.dart`) parses `:id` as an int; a non-integer id returns 400 automatically. Declare any other typed path parameter as a const next to `idParam` (see the `relic-api` skill).

## 14. Mount the routes: `lib/src/routes/api_routes.dart`

Add the import, a new parameter, and inject the routes into the `/api/v1` group with the shared access rules:

```dart
RelicRouter buildRouter({
  required TokenService tokens,
  required HealthController healthController,
  required AuthController authController,
  required UserController userController,
  required ProductController productController,
}) {
  // Reusable access rules.
  final authenticated = authenticate(tokens); // 401 without a valid token
  final adminOnly = requireRole(Role.admin); // 403 unless admin
  final adminWrites = requireRole(Role.admin, only: writeMethods);

  final router = RelicRouter()..inject(HealthRoutes(healthController));

  router.group('/api/v1')
    ..inject(
      AuthRoutes(
        authController,
        authenticated: authenticated,
        adminOnly: adminOnly,
      ),
    )
    // Reads: any logged-in user. Writes: admins only.
    ..inject(
      UserRoutes(userController, middleware: [authenticated, adminWrites]),
    )
    ..inject(
      ProductRoutes(
        productController,
        middleware: [authenticated, adminWrites],
      ),
    );
  // ... fallback unchanged ...
}
```

Access rules (already defined at the top of `buildRouter`):

| Middleware list | Effect |
| --- | --- |
| `[authenticated, adminWrites]` | Any logged-in user can read; only admins can create, update or delete (used above) |
| `[authenticated]` | Any logged-in user can do everything |
| `[authenticated, adminOnly]` | Admins only, even for reads |
| `[]` | Public |

For other middleware on a resource (rate limit, JSON-only, ...) see [adding-middleware.md](adding-middleware.md).

Inside a controller, `req.auth` gives the caller (`userId`, `email`, `role`); import `../middleware/authenticate.dart`.

## 15. Wire it up: `lib/src/app.dart`

Build repository → service → controller and pass the controller to `buildRouter`:

```dart
RelicApp buildApp(AppConfig config, {required AppDatabase database}) {
  final users = OrmUserRepository(database);
  final hasher = BcryptPasswordHasher(cost: config.auth.bcryptCost);
  final tokens = JwtTokenService(
    secret: config.auth.jwtSecret,
    ttl: config.auth.tokenTtl,
  );
  final userService = UserService(users, hasher);
  final authService = AuthService(users, hasher, tokens);
  final productService = ProductService(OrmProductRepository(database));

  final router = buildRouter(
    tokens: tokens,
    healthController: HealthController(pingDatabase: database.ping),
    authController: AuthController(authService, userService),
    userController: UserController(userService),
    productController: ProductController(productService),
  );
  // ... global middleware unchanged ...
}
```

(plus the three imports: `controllers/product_controller.dart`, `repositories/product_repository.dart`, `services/product_service.dart`).

## 16. Fake repository: `test/support/fake_product_repository.dart`

```dart
import 'package:play_with_relic/src/entities/product.dart';
import 'package:play_with_relic/src/repositories/product_repository.dart';

/// In-memory [ProductRepository] for fast unit tests of services (no DB).
class FakeProductRepository implements ProductRepository {
  final _rows = <int, Product>{};
  var _nextId = 1;

  @override
  Future<List<Product>> findAll() async => _rows.values.toList();

  @override
  Future<Product?> findById(int id) async => _rows[id];

  @override
  Future<Product?> findBySku(String sku) async =>
      _rows.values.where((p) => p.sku == sku).firstOrNull;

  @override
  Future<Product> create({
    required String name,
    required String sku,
    required int priceCents,
    required int stock,
  }) async {
    final product = Product(
      id: _nextId++,
      name: name,
      sku: sku,
      priceCents: priceCents,
      stock: stock,
      createdAt: DateTime.now(),
    );
    return _rows[product.id] = product;
  }

  @override
  Future<Product> update(Product product) async => _rows[product.id] = product;

  @override
  Future<bool> delete(int id) async => _rows.remove(id) != null;
}
```

## 17. Unit tests: `test/unit/product_service_test.dart`

No database needed (`make test-unit`).

```dart
import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/dtos/product/create_product_dto.dart';
import 'package:play_with_relic/src/dtos/product/update_product_dto.dart';
import 'package:play_with_relic/src/services/product_service.dart';
import 'package:test/test.dart';

import '../support/fake_product_repository.dart';

void main() {
  late ProductService service;

  setUp(() => service = ProductService(FakeProductRepository()));

  const book = CreateProductDto(
    name: 'Dart book',
    sku: 'DART-1',
    priceCents: 4900,
    stock: 10,
  );

  test('creates and fetches a product', () async {
    final created = await service.create(book);
    final fetched = await service.getById(created.id);
    expect(fetched.sku, 'DART-1');
  });

  test('rejects duplicate SKU with ConflictException', () async {
    await service.create(book);
    expect(() => service.create(book), throwsA(isA<ConflictException>()));
  });

  test('update changes only sent fields and sets updatedAt', () async {
    final p = await service.create(book);
    final updated = await service.update(
      p.id,
      const UpdateProductDto(stock: 3),
    );
    expect(updated.stock, 3);
    expect(updated.name, 'Dart book');
    expect(updated.updatedAt, isNotNull);
  });

  test('missing product throws NotFoundException', () {
    expect(() => service.getById(99), throwsA(isA<NotFoundException>()));
    expect(() => service.delete(99), throwsA(isA<NotFoundException>()));
  });

  group('CreateProductDto.validated', () {
    test('normalizes input and strips unknown keys', () {
      final dto = CreateProductDto.validated({
        'name': ' Dart book ',
        'sku': 'dart-1',
        'priceCents': 4900,
        'stock': 10,
        'hack': true,
      });
      expect(dto, book);
    });

    test('rejects negative numbers and missing fields', () {
      expect(
        () => CreateProductDto.validated({'name': 'x', 'priceCents': -1}),
        throwsA(
          isA<ValidationException>().having(
            (e) => (e.details as Map).keys,
            'fields',
            containsAll(['sku', 'priceCents', 'stock']),
          ),
        ),
      );
    });
  });
}
```

## 18. Integration test: `test/integration/products_api_test.dart`

Real HTTP against the real Postgres test database. `setUp` empties the tables, creates the admin with `bootstrapAdmin`, and logs in to get `adminToken`. `bcryptCost: 4` keeps hashing fast in tests. If other tables reference yours with foreign keys, add `CASCADE` to the `TRUNCATE`.

```dart
import 'dart:convert';
import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// Runs against the real PostgreSQL *test* database. Needs `make db-up`.
void main() {
  const config = AppConfig(
    logRequests: false,
    auth: AuthConfig(
      bcryptCost: 4, // fast hashing in tests
      adminEmail: 'admin@test.io',
      adminPassword: 'admin-pass-1',
    ),
  );

  late AppDatabase database;
  late RelicApp app;
  late Uri base;
  late String adminToken;
  final client = HttpClient();

  Future<(int, Map<String, dynamic>?)> send(
    String method,
    String path, {
    Object? json,
    String? token,
  }) async {
    final req = await client.openUrl(method, base.resolve(path));
    if (token != null) req.headers.set('authorization', 'Bearer $token');
    if (json != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(json));
    }
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    return (
      res.statusCode,
      text.isEmpty ? null : jsonDecode(text) as Map<String, dynamic>,
    );
  }

  Future<String> login(String email, String password) async {
    final (status, body) = await send(
      'POST',
      '/api/v1/auth/login',
      json: {'email': email, 'password': password},
    );
    expect(status, 200);
    return body!['data']['accessToken'] as String;
  }

  setUpAll(() async {
    final dbConfig = AppConfig.load().database.forTests();
    database = openDatabase(dbConfig);
    if (!await database.ping()) {
      fail(
        'PostgreSQL test DB "${dbConfig.name}" unreachable. Run `make db-up`.',
      );
    }
    await migrateDatabase(database);
  });

  setUp(() async {
    await database.session.run('TRUNCATE products, users RESTART IDENTITY');
    await bootstrapAdmin(config, database);
    app = buildApp(config, database: database);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
    adminToken = await login('admin@test.io', 'admin-pass-1');
  });

  tearDown(() => app.close());
  tearDownAll(() async {
    client.close(force: true);
    await database.close();
  });

  const book = {
    'name': 'Dart book',
    'sku': 'dart-1',
    'priceCents': 4900,
    'stock': 10,
  };

  test('full CRUD on /api/v1/products as admin', () async {
    var (status, body) = await send(
      'POST',
      '/api/v1/products',
      json: book,
      token: adminToken,
    );
    expect(status, 201);
    expect(body!['data']['sku'], 'DART-1');
    final id = body['data']['id'];

    (status, body) = await send('GET', '/api/v1/products', token: adminToken);
    expect(status, 200);
    expect(body!['data'], hasLength(1));

    (status, body) = await send(
      'PATCH',
      '/api/v1/products/$id',
      json: {'stock': 3},
      token: adminToken,
    );
    expect(status, 200);
    expect(body!['data']['stock'], 3);

    (status, body) = await send(
      'DELETE',
      '/api/v1/products/$id',
      token: adminToken,
    );
    expect(status, 204);

    (status, body) = await send(
      'GET',
      '/api/v1/products/$id',
      token: adminToken,
    );
    expect(status, 404);
  });

  test('duplicate SKU returns 409', () async {
    var (status, _) = await send(
      'POST',
      '/api/v1/products',
      json: book,
      token: adminToken,
    );
    expect(status, 201);
    (status, _) = await send(
      'POST',
      '/api/v1/products',
      json: book,
      token: adminToken,
    );
    expect(status, 409);
  });

  test('no token → 401; normal user can read but not write (403)', () async {
    var (status, _) = await send('GET', '/api/v1/products');
    expect(status, 401);

    (status, _) = await send(
      'POST',
      '/api/v1/users',
      json: {'name': 'Ada', 'email': 'ada@test.io', 'password': 'user-pass-1'},
      token: adminToken,
    );
    expect(status, 201);
    final userToken = await login('ada@test.io', 'user-pass-1');

    (status, _) = await send('GET', '/api/v1/products', token: userToken);
    expect(status, 200);
    (status, _) = await send(
      'POST',
      '/api/v1/products',
      json: book,
      token: userToken,
    );
    expect(status, 403);
  });

  test('validation errors return 422 with details', () async {
    final (status, body) = await send(
      'POST',
      '/api/v1/products',
      json: {'name': '', 'priceCents': -5},
      token: adminToken,
    );
    expect(status, 422);
    expect(
      body!['error']['details'],
      containsPair('priceCents', isA<String>()),
    );
  });
}
```

## 19. REST Client requests: `http/07-products.http`

Run these top to bottom: the login saves the token, and the create request saves the id and SKU for the others.

```http
# Products — CRUD flow as admin. Run the requests TOP TO BOTTOM:
# the login stores the token, "createProduct" stores the new id/sku.

@adminToken = {{loginAdmin.response.body.$.data.accessToken}}
@productId = {{createProduct.response.body.$.data.id}}
@productSku = {{createProduct.response.body.$.data.sku}}

### Login as admin (200) — SEND THIS FIRST
# @name loginAdmin
POST http://127.0.0.1:8080/api/v1/auth/login
Content-Type: application/json

{
  "email": "admin@example.com",
  "password": "admin12345"
}

### Create product (201) — name trimmed, sku uppercased
# @name createProduct
POST http://127.0.0.1:8080/api/v1/products
Content-Type: application/json
Authorization: Bearer {{adminToken}}

{
  "name": "  Dart book  ",
  "sku": "book-{{$guid}}",
  "priceCents": 4900,
  "stock": 10
}

### List products (200)
GET http://127.0.0.1:8080/api/v1/products
Authorization: Bearer {{adminToken}}

### Get product by id (200)
GET http://127.0.0.1:8080/api/v1/products/{{productId}}
Authorization: Bearer {{adminToken}}

### Create with the same sku (409)
POST http://127.0.0.1:8080/api/v1/products
Content-Type: application/json
Authorization: Bearer {{adminToken}}

{
  "name": "Copy",
  "sku": "{{productSku}}",
  "priceCents": 100,
  "stock": 1
}

### Patch stock (200) — only the sent fields change
PATCH http://127.0.0.1:8080/api/v1/products/{{productId}}
Content-Type: application/json
Authorization: Bearer {{adminToken}}

{
  "stock": 3
}

### Invalid payload (422) — negative price, missing fields
POST http://127.0.0.1:8080/api/v1/products
Content-Type: application/json
Authorization: Bearer {{adminToken}}

{
  "name": "Bad",
  "priceCents": -1
}

### List without a token (401)
GET http://127.0.0.1:8080/api/v1/products

### Delete product (204)
DELETE http://127.0.0.1:8080/api/v1/products/{{productId}}
Authorization: Bearer {{adminToken}}

### Get deleted product (404)
GET http://127.0.0.1:8080/api/v1/products/{{productId}}
Authorization: Bearer {{adminToken}}
```

## 20. Document it: `endpoint.md`

Add a row per endpoint to the summary table at the top, then a `## Products` section with the object fields, body rules, an example request and the possible responses, following the `## Users` section.

## 21. Run the checks

```bash
make db-up          # Postgres must be running
make gen            # if you changed any model / freezed class since step 9
dart format .
dart analyze        # must print: No issues found!
dart test           # unit + integration, all must pass
make serve          # applies migration v003 at startup
```

Then open `http/07-products.http` and click **Send Request** on each request, starting with the login.

---

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| Editor errors: `_$Product` undefined, missing `part` file | Run `make gen` |
| `db.products` doesn't exist | Run `make gen-orm` after editing `models.dart` |
| Server fails at startup with a migration / catalog / fingerprint error | A migration was edited after being applied, or `history.dart` is missing a step. In dev only: `make db-reset` (deletes all data) |
| `Route /api/v1/products not found` (404) | Routes not injected in `api_routes.dart`, or the server wasn't restarted |
| 401 on every request | No `Authorization: Bearer <token>` header, or the token expired; log in again |
| 403 on writes | The token belongs to a `user`, not an `admin` |
| 500 instead of 409 on duplicates | `_guardUnique` missing around `create`/`update` in the repository |
| 422 on fields you didn't send in PATCH | The update schema must use `.partial()` |
| Integration tests interfere with each other | Each test file must `TRUNCATE` its own tables in `setUp` |

## Shortcut

In Claude Code you can also say: *"add a products resource with name, sku, priceCents, stock"*. The project's `new-resource` skill follows these same steps.
