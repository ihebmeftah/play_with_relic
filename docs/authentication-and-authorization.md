# Authentication and authorization

This guide explains how the API knows **who** is calling (authentication) and **what** they may do (authorization), and how to protect a new endpoint.

| Question | Name | Failure | Where |
| --- | --- | --- | --- |
| Who are you? | Authentication | **401 Unauthorized** | `POST /api/v1/auth/login`, `authenticate()` middleware |
| Are you allowed to do this? | Authorization | **403 Forbidden** | `requireRole()` middleware, rules in services |

401 means "log in (again)". 403 means "you are logged in, but this is not for you". Don't swap them: clients use 401 to send the user back to the login screen.

## Files

| File | Role |
| --- | --- |
| `lib/src/core/security/password_hasher.dart` | `PasswordHasher` interface + `BcryptPasswordHasher` |
| `lib/src/core/security/token_service.dart` | `TokenService` interface + `JwtTokenService`; `AuthClaims` (`userId`, `email`, `role`) |
| `lib/src/entities/role.dart` | `Role` enum: `user`, `admin` |
| `lib/src/services/auth_service.dart` | Login, "who am I", first-admin bootstrap |
| `lib/src/middleware/authenticate.dart` | Bearer token → `req.auth` (401 otherwise) |
| `lib/src/middleware/require_role.dart` | Role check (403 otherwise); `writeMethods` |
| `lib/src/routes/api_routes.dart` | Builds the access rules and applies them to route groups |
| `lib/src/routes/auth_routes.dart` | `/auth/login`, `/auth/me`, `/auth/register` |

Both security classes sit behind interfaces, so services never import `bcrypt` or `dart_jsonwebtoken` directly. Unit tests use `test/support/fake_password_hasher.dart` instead of slow real bcrypt.

---

## 1. Authentication

### The flow

```text
client                                     server
  │ POST /api/v1/auth/login                  │
  │ {"email", "password"}  ─────────────────▶│ AuthService.login
  │                                          │   find user by email
  │                                          │   bcrypt-verify the password
  │                                          │   sign a JWT (sub, email, role)
  │◀──────── 200 {"data": {accessToken, ...}}│
  │                                          │
  │ GET /api/v1/users                        │
  │ Authorization: Bearer <accessToken> ────▶│ authenticate(): verify the JWT
  │                                          │   → req.auth = (userId, email, role)
  │◀──────────────────────────── 200 / 401   │ controller
```

### Login: `POST /api/v1/auth/login`

```bash
curl -s -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email": "admin@example.com", "password": "change-me-admin"}'
```

```json
{
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "tokenType": "Bearer",
    "expiresIn": 3600,
    "user": { "id": 1, "name": "Admin", "email": "admin@example.com", "role": "admin", "createdAt": "...", "updatedAt": null }
  }
}
```

A wrong email and a wrong password both return the same `401 Invalid email or password`. For an unknown email, `AuthService` still checks the password against a dummy hash, so both cases take about the same time. That stops attackers from finding out which emails have accounts, either from the message or from the response time.

### Passwords (bcrypt)

- Passwords are stored only as a bcrypt hash in `users.password_hash`. `UserResponseDto` never contains the password or the hash.
- `BCRYPT_COST` sets the work factor (4–31, default 10). Each +1 doubles the hashing time. Tests use 4 to stay fast.
- bcrypt ignores everything after 72 bytes, so the schemas reject passwords longer than 72 characters. On create and update, passwords need at least 8 characters (`userPasswordSchema` in `dtos/user/user_schemas.dart`).
- Users who existed before migration `v002` got the placeholder hash `'!'`. It never matches, so those users can't log in until an admin sets a password for them (`PATCH /api/v1/users/:id` with `{"password": "..."}`).

### Access tokens (JWT)

`JwtTokenService` signs HS256 JWTs with `JWT_SECRET`:

| Claim | Value |
| --- | --- |
| `sub` | user id |
| `email` | user email |
| `role` | `user` or `admin` |
| `iss` | `play_with_relic` (checked on verify) |
| `exp` | now + `JWT_TTL_MINUTES` |

`verify()` turns a valid token into `AuthClaims`. Otherwise it throws `UnauthorizedException`, with the message `Token expired` or `Invalid token`.

### The `authenticate` middleware

```dart
Middleware authenticate(TokenService tokens)
```

It reads `Authorization: Bearer <token>`. The `Bearer` word is case-insensitive. The middleware verifies the token and stores the claims on the request:

- No header, or a header that doesn't start with `Bearer ` → `401 Missing bearer token`
- Bad signature, wrong issuer or malformed token → `401 Invalid token`
- Expired → `401 Token expired`

Behind it, any handler or middleware can read the caller:

```dart
import '../middleware/authenticate.dart';

final AuthClaims caller = req.auth; // (userId, email, role)
```

`req.auth` is only set behind `authenticate`. If you read it on a route without that middleware, Relic throws a `StateError`, and the client gets a **500**, not a 401.

### Tokens are stateless: what that means

The server never looks a token up in the database. It only checks the signature and the expiry. So, until a token expires:

- **Changing a user's role doesn't affect their existing token.** A user demoted from `admin` keeps admin rights until their token expires. `requireRole` reads the role from the token, not from the database.
- **Deleting a user doesn't revoke their token** for most routes. `GET /auth/me` returns 401 because it loads the user, but `GET /api/v1/users` still works.
- **There is no logout on the server.** The client simply forgets the token.
- **Changing `JWT_SECRET` logs everybody out**, because all existing tokens become invalid. Use this in an emergency.

Keep `JWT_TTL_MINUTES` short (the default is 60) to limit this window. If you need instant revocation, add a check against the database (for example, a `tokenVersion` column compared in `authenticate`) or refresh tokens. Neither exists yet.

---

## 2. Authorization

### Roles

```dart
enum Role { user, admin }
```

| Role | Can |
| --- | --- |
| `user` | Log in, read users, `GET /auth/me` |
| `admin` | Everything, including creating, updating and deleting users and `POST /auth/register` |

The role is stored as text in `users.role`. An unknown stored value becomes `user` (`Role.parse`), so a bad value never grants more rights.

### The `requireRole` middleware

```dart
Middleware requireRole(Role role, {Set<Method>? only})
```

- `requireRole(Role.admin)` → 403 for anyone who isn't an admin, whatever the method.
- `requireRole(Role.admin, only: writeMethods)` → the check applies only to `POST`, `PUT`, `PATCH` and `DELETE`, so reads pass through.
- On failure: `403 Requires the admin role`.

It reads `req.auth`, so it must run **after** `authenticate`. See [Order matters](#order-matters).

### Rules that need data belong in services

Middleware only sees the request and the token. A rule that needs the database or the target record goes in the **service** and throws an `AppException`. The existing example is in `UserService`: deleting or demoting the **last admin** throws `ConflictException('Cannot remove the last admin')` (409). Without that rule, nobody could manage users any more.

Use `ForbiddenException` (403) when the rule is about *who* is asking, and `ConflictException` (409) when the rule is about the *state of the data*.

### The access rules in `api_routes.dart`

```dart
final authenticated = authenticate(tokens); // 401 without a valid token
final adminOnly = requireRole(Role.admin); // 403 unless admin
final adminWrites = requireRole(Role.admin, only: writeMethods);
```

The current map:

| Route | Rule |
| --- | --- |
| `GET /health`, `GET /docs`, `GET /openapi.json` | public |
| `POST /api/v1/auth/login` | public |
| `GET /api/v1/auth/me` | `authenticated` |
| `POST /api/v1/auth/register` | `authenticated` + `adminOnly` |
| `/api/v1/users` (all) | `authenticated` + `adminWrites` |

---

## 3. Protecting an endpoint

### Recipe A: a whole resource

Resource routes take a `middleware` list, applied outermost first (see `UserRoutes`). Choose the list when you inject the routes in `api_routes.dart`:

```dart
router.group('/api/v1')
  ..inject(
    ProductRoutes(productController, middleware: [authenticated, adminWrites]),
  );
```

| Middleware list | Effect |
| --- | --- |
| `[authenticated, adminWrites]` | Any logged-in user reads; only admins write |
| `[authenticated]` | Any logged-in user can do everything |
| `[authenticated, adminOnly]` | Admins only, even for reads |
| `[]` | Public |

Inside the routes class, apply the list to the group:

```dart
final products = router.group('/products')
  ..get('/', _controller.index)
  // ...
  ;
for (final m in middleware) {
  products.use('/', m); // same path: first registered = outermost
}
```

The step-by-step version is in [adding-a-feature.md](adding-a-feature.md), step 14.

### Recipe B: one route

When routes in the same group need different rules, wrap each handler. A middleware is just `Handler Function(Handler)`, so call it on the handler. The outer call runs first. This is how `AuthRoutes` makes login public and register admin-only:

```dart
router.group('/auth')
  ..post('/login', _controller.login) // public
  ..post('/register', authenticated(adminOnly(_controller.register)))
  ..get('/me', authenticated(_controller.me));
```

### Recipe C: use the caller in a controller

Read `req.auth` in the controller and pass plain values or `AuthClaims` to the service. Services must not import `package:relic`, but `AuthClaims` lives in `core/security/token_service.dart`, so services may use it. `AuthService.me` already does.

```dart
// controller
Future<Response> me(Request req) async {
  final user = await _auth.me(req.auth);
  return JsonResponse.ok({'data': UserResponseDto.fromEntity(user).toJson()});
}
```

### Recipe D: ownership ("only your own")

Example: let users edit **their own** account, but not their role, while admins can edit anyone. This rule needs the caller **and** the target id, so it goes in the service:

```dart
// services/user_service.dart
Future<User> update(int id, UpdateUserDto dto, {required AuthClaims caller}) async {
  if (caller.role != Role.admin) {
    if (caller.userId != id) {
      throw const ForbiddenException('You can only edit your own account');
    }
    if (dto.role != null) {
      throw const ForbiddenException('Only admins can change roles');
    }
  }
  // ... existing update logic ...
}

// controllers/user_controller.dart
final user = await _service.update(id, dto, caller: req.auth);
```

The route then needs `authenticated` but not `adminWrites` for `PUT`/`PATCH`. Use Recipe B to keep `POST` and `DELETE` admin-only. Add unit tests for both the "self" case and the "someone else" case.

### Recipe E: a new role

1. Add the value to `Role` in `entities/role.dart` (for example `editor`). The column is plain text, so no migration is needed.
2. `userRoleSchema` uses `Role.values`, so the new value is accepted automatically. Update its error message (`'Role must be one of: user, admin'`).
3. Add it to the `Role` schema `enum` in `lib/src/docs/openapi_spec.dart`.
4. Use it: `requireRole(Role.editor)`. `requireRole` checks for **one exact role**, so an admin doesn't pass `requireRole(Role.editor)`. If you need "editor or admin", add a `Set<Role>` variant to the middleware.

### Order matters

Registration order decides execution order. On the same path, the first one registered is the outermost. Always:

```text
authenticate → requireRole → other checks (require JSON, rate limit, ...) → controller
```

- `requireRole` before `authenticate` → 500, because `req.auth` isn't set yet.
- `requireJson` before `authenticate` → a client without a token gets 415 instead of 401, which leaks details to anonymous callers.

### Checklist for a protected endpoint

1. Pick the rule (Recipe A or B). Use a service rule if it depends on data (Recipe D).
2. Document it in Swagger (`lib/src/docs/openapi_spec.dart`): set `'security': _bearer` on the operation and list the `401` response (`_errorResponse('Unauthorized')`). Add `403` (`'Forbidden'`) for admin-only operations. For a public operation inside `/api/v1`, set `'security': <Object>[]`, like login.
3. Integration test (`test/integration/`): the endpoint returns 401 without a token, 403 with a `user` token (if admin-only), and 2xx with the right token. See `users_api_test.dart` for the `login()` / `createUser()` helpers.
4. Update the summary tables in `endpoint.md` and `README.md` (Auth column).

---

## 4. The first admin

Only admins can create accounts, so the first admin comes from config. At startup, `bootstrapAdmin` (in `app.dart`) runs:

- If an admin already exists, nothing happens.
- If `ADMIN_EMAIL` and `ADMIN_PASSWORD` are set: if a user already has that email, that user becomes admin (their password is unchanged). Otherwise a new admin account is created.
- If they're not set and there's no admin, the startup log warns: `⚠️  no admin yet: set ADMIN_EMAIL and ADMIN_PASSWORD in .env`.

The result is printed at startup on the `🔐` line.

## 5. Configuration

| Key | Default | Notes |
| --- | --- | --- |
| `JWT_SECRET` | a dev-only value | **Set it in production.** At least 32 characters, or startup fails. Generate one: `openssl rand -base64 48` |
| `JWT_TTL_MINUTES` | `60` | Token lifetime |
| `BCRYPT_COST` | `10` | 10–12 for production |
| `ADMIN_EMAIL` / `ADMIN_PASSWORD` | unset | First admin (see above) |
| `ADMIN_NAME` | `Admin` | Name of the first admin |

## 6. Trying it

**Swagger UI** (<http://127.0.0.1:8080/docs>): run **POST /api/v1/auth/login**, copy `accessToken`, click **Authorize**, paste the token (without `Bearer `), then call any route. The token survives a page reload.

**curl:**

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"change-me-admin"}' \
  | sed -E 's/.*"accessToken":"([^"]+)".*/\1/')

curl http://127.0.0.1:8080/api/v1/users -H "authorization: Bearer $TOKEN"
```

## 7. Testing

- **Middleware without a database:** `test/unit/auth_middleware_test.dart` builds a tiny app with `authenticate` + `requireRole` and signs tokens with a test `JwtTokenService`.
- **Services:** `test/unit/auth_service_test.dart` uses `FakeUserRepository` + `FakePasswordHasher`.
- **Tokens:** `test/unit/token_service_test.dart`.
- **End to end:** `test/integration/users_api_test.dart` bootstraps an admin with `bcryptCost: 4` and logs in through the real endpoint.

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| `401 Missing bearer token` | No `Authorization` header, or it doesn't start with `Bearer ` |
| `401 Invalid token` | Copied incompletely, signed with another `JWT_SECRET`, or the server's secret changed |
| `401 Token expired` | Log in again |
| `401 Invalid email or password` for a user created before v002 | Placeholder hash `'!'`: an admin must set a password for that user |
| `403 Requires the admin role` | The token belongs to a `user`. If you just promoted the user, log in again to get a token with the new role |
| 500 with `ContextProperty value not found` in the log | `req.auth` was read on a route without `authenticate`, or `requireRole` was registered before it |
| Startup fails: `JWT_SECRET must be at least 32 characters` | Use a longer secret |
| Nobody can log in on a fresh database | Set `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `.env` and restart |
