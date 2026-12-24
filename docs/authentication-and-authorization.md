# Authentication and authorization

This guide explains how the API knows **who** is calling (authentication) and **what** they may do (authorization), and how to protect a new endpoint.

There are two kinds of account, in two tables:

| Table | Entity | JWT `role` | Can |
| --- | --- | --- | --- |
| `admins` | `Admin` | `admin` | Sign up (`POST /auth/register`), manage **their own** users (`/api/v1/users`) |
| `users` | `User` (`adminId` → `admins.id`, cascade delete) | `user` | Log in, `GET /auth/me` |

There is no `role` column: the role is *which table the account is in*, and it lives only in the token. An email is unique across both tables, so one login endpoint serves both.

| Question | Name | Failure | Where |
| --- | --- | --- | --- |
| Who are you? | Authentication | **401 Unauthorized** | `POST /api/v1/auth/login`, `authenticate()` middleware |
| Are you allowed to do this? | Authorization | **403 Forbidden** | `requireRole()` middleware, rules in services |

401 means "log in (again)". 403 means "you are logged in, but this is not for you". Don't swap them: clients use 401 to send the user back to the login screen.

## Files

| File | Role |
| --- | --- |
| `lib/src/core/security/password_hasher.dart` | `PasswordHasher` interface + `BcryptPasswordHasher` |
| `lib/src/core/security/token_service.dart` | `TokenService` interface + `JwtTokenService`; `AuthClaims` (`id`, `email`, `role`) |
| `lib/src/entities/role.dart` | `Role` enum: `user`, `admin` (JWT claim only, not stored) |
| `lib/src/entities/account.dart` | `Account` = `AdminAccount(Admin)` or `UserAccount(User)`: what login/tokens/`me` work with |
| `lib/src/services/auth_service.dart` | Login (both tables), admin sign-up, "who am I", first-admin bootstrap |
| `lib/src/services/email_rules.dart` | `ensureEmailFree`: an email must be free in `admins` **and** `users` |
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
  │                                          │   find email in admins, then users
  │                                          │   bcrypt-verify the password
  │                                          │   sign a JWT (sub, email, role)
  │◀──────── 200 {"data": {accessToken, ...}}│
  │                                          │
  │ GET /api/v1/users                        │
  │ Authorization: Bearer <accessToken> ────▶│ authenticate(): verify the JWT
  │                                          │   → req.auth = (id, email, role)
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

- Passwords are stored only as a bcrypt hash in `admins.password_hash` / `users.password_hash`. Response DTOs never contain the password or the hash.
- `BCRYPT_COST` sets the work factor (4–31, default 10). Each +1 doubles the hashing time. Tests use 4 to stay fast.
- bcrypt ignores everything after 72 bytes, so the schemas reject passwords longer than 72 characters. On create and update, passwords need at least 8 characters (`userPasswordSchema` in `dtos/user/user_schemas.dart`).
- Users who existed before migration `v002` got the placeholder hash `'!'`. It never matches, so those users can't log in until an admin sets a password for them (`PATCH /api/v1/users/:id` with `{"password": "..."}`).

### Access tokens (JWT)

`JwtTokenService` signs HS256 JWTs with `JWT_SECRET`:

| Claim | Value |
| --- | --- |
| `sub` | account id: a row id in `admins` (role `admin`) or `users` (role `user`) |
| `email` | account email |
| `role` | `admin` or `user`: which table `sub` points into. Ids repeat across the two tables, so always read `id` together with `role` |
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

final AuthClaims caller = req.auth; // (id, email, role)
```

`req.auth` is only set behind `authenticate`. If you read it on a route without that middleware, Relic throws a `StateError`, and the client gets a **500**, not a 401.

### Tokens are stateless: what that means

The server never looks a token up in the database. It only checks the signature and the expiry. So, until a token expires:

- **Deleting an account doesn't revoke its token.** `GET /auth/me` returns 401 because it loads the account. A deleted admin's token still passes `requireRole`, but their `/users` list is empty because their users were cascade-deleted.
- **There is no logout on the server.** The client simply forgets the token.
- **Changing `JWT_SECRET` logs everybody out**, because all existing tokens become invalid. Use this in an emergency.

Keep `JWT_TTL_MINUTES` short to limit this window: refresh tokens make short access tokens painless.

### Refresh tokens

| | Access token | Refresh token |
| --- | --- | --- |
| Form | JWT, verified without the DB | Random 256 bits (base64url), only its SHA-256 is stored in `refresh_tokens` |
| Lifetime | `JWT_TTL_MINUTES` | `REFRESH_TTL_DAYS` (default 30) |
| Sent to | every protected route (`Authorization: Bearer`) | `POST /auth/refresh`, `POST /auth/logout` only (JSON body) |
| Revocable | no (until it expires) | yes: `revoked_at`; deleting the account cascades |

- Login and register create one (`AuthService._signIn`).
- `POST /auth/refresh` (`AuthService.refresh`) looks the hash up, rejects unknown/revoked (`Invalid refresh token`) or expired (`Refresh token expired`) tokens, then **revokes it atomically** (`UPDATE ... WHERE revoked_at IS NULL`; if two requests race with the same token, only one wins) and issues a new access + refresh pair for the same account and role. **Rotation**: each refresh token works once.
- `POST /auth/logout` revokes it. Old revoked/expired rows are not cleaned up automatically yet.
- Codec: `core/security/refresh_token_codec.dart` (`SecureRefreshTokenCodec`); repository: `repositories/refresh_token_repository.dart`.

**Client flow** (the Flutter app does this in `AuthInterceptor` + `TokenRefresher`): on a `401` from a request that carried a token, call refresh **once** (share the call between parallel requests, or rotation makes the second one fail), save both new tokens, retry the request. If refresh returns an error response, log out. On app start with a saved session, refresh first.

---

## 2. Authorization

### Roles

```dart
enum Role { user, admin }
```

| Role | Can |
| --- | --- |
| `user` | Log in, `GET /auth/me` |
| `admin` | Everything a user can, plus CRUD on **their own** users |

The role is not stored. `JwtTokenService.issue(Account)` writes `account.role` (`AdminAccount` → `admin`, `UserAccount` → `user`). `Role.parse` turns an unknown claim into `user`, so a bad value never grants more rights.

### The `requireRole` middleware

```dart
Middleware requireRole(Role role, {Set<Method>? only})
```

- `requireRole(Role.admin)` → 403 for anyone who isn't an admin, whatever the method.
- `requireRole(Role.admin, only: writeMethods)` → the check applies only to `POST`, `PUT`, `PATCH` and `DELETE`, so reads pass through.
- On failure: `403 Requires the admin role`.

It reads `req.auth`, so it must run **after** `authenticate`. See [Order matters](#order-matters).

### Rules that need data belong in services

Middleware only sees the request and the token. A rule that needs the database or the target record goes in the **service** and throws an `AppException`. The existing example is ownership in `UserService`: every method takes the caller's admin id (`req.auth.id`), and a user owned by another admin is reported as `NotFoundException` (404, so it doesn't reveal that the id exists). Another one is `ensureEmailFree` (409 when the email is used in either table).

Use `ForbiddenException` (403) when the rule is about *who* is asking, and `ConflictException` (409) when the rule is about the *state of the data*.

### The access rules in `api_routes.dart`

```dart
final authenticated = authenticate(tokens); // 401 without a valid token
final adminOnly = requireRole(Role.admin); // 403 unless admin
```

`requireRole(Role.admin, only: writeMethods)` is also available for "anyone reads, admins write" resources.

The current map:

| Route | Rule |
| --- | --- |
| `GET /health`, `GET /docs`, `GET /openapi.json` | public |
| `POST /api/v1/auth/login` | public (admins and users) |
| `POST /api/v1/auth/register` | public (creates an admin) |
| `GET /api/v1/auth/me` | `authenticated` |
| `/api/v1/users` | `authenticated` + `requirePermissions` (`users.view/create/update/delete`; reads also for project/task editors), scoped to the workspace in `UserService` |
| `/api/v1/departments` | writes `adminOnly`; reads like `/users` |
| `/api/v1/projects`, `/api/v1/tasks` | reads: any account (restricted users see only their own unless `*.viewAll`); writes: `projects.*` / `tasks.*` |
| `/api/v1/meetings` | read: the admin, the organizer and invited people (others 404); create and `/meetings/people`: `meetings.create`; change / delete: the admin, or the organizer with `meetings.create` |
| `/api/v1/calendar`, `/api/v1/search` | any account, only what it can see elsewhere |
| `/api/v1/reports/:type` | any account, only what it can see elsewhere; `team` needs a `users.*` permission |
| `/api/v1/inbox/*` | `authenticated` + `requirePermission(Permission.inbox)`; the socket `/inbox/ws` is open to every signed-in account (presence) |
| `/api/v1/attachments` | `authenticated` (an upload is usable only by its uploader until attached) |

### Permissions

Users carry a set of `Permission` keys (`entities/permission.dart`, stored comma-separated in `users.permissions`, default `inbox`); admins implicitly have all of them (`Account.can`). `authenticate(tokens, ensureActive: ...)` reloads the account on every request and exposes it as `req.account`, so a changed permission applies to the next request. Route-level checks use `requirePermissions({Method.post: {Permission.projectsCreate}, ...})` (403 `Requires one of: ...`); row-level visibility stays in services (`req.visibleTo(...)`). Only the admin may change `permissions`.

---

## 3. Protecting an endpoint

### Recipe A: a whole resource

Resource routes take a `middleware` list, applied outermost first (see `UserRoutes`). Choose the list when you inject the routes in `api_routes.dart`:

```dart
router.group('/api/v1')
  ..inject(
    ProductRoutes(productController, middleware: [authenticated, adminOnly]),
  );
```

| Middleware list | Effect |
| --- | --- |
| `[authenticated, requireRole(Role.admin, only: writeMethods)]` | Any logged-in account reads; only admins write |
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

When routes in the same group need different rules, wrap each handler. A middleware is just `Handler Function(Handler)`, so call it on the handler. The outer call runs first. This is how `AuthRoutes` keeps login and register public but `me` protected:

```dart
router.group('/auth')
  ..post('/login', _controller.login) // public
  ..post('/register', _controller.register) // public
  ..get('/me', authenticated(_controller.me));
// An admin-only single route would be: authenticated(adminOnly(handler))
```

### Recipe C: use the caller in a controller

Read `req.auth` in the controller and pass plain values or `AuthClaims` to the service. Services must not import `package:relic`, but `AuthClaims` lives in `core/security/token_service.dart`, so services may use it. `AuthService.me` already does.

```dart
// controller
Future<Response> me(Request req) async {
  final account = await _auth.me(req.auth); // looks in admins or users by role
  return JsonResponse.ok({
    'data': AccountResponseDto.fromAccount(account).toJson(),
  });
}
```

### Recipe D: ownership ("only your own")

`UserService` already does this: admins only see their own users. The rule needs the caller **and** the target, so it lives in the service, and the controller passes `req.auth.id`:

```dart
// services/user_service.dart
Future<User> getById(int adminId, int id) async {
  final user = await _users.findById(id);
  if (user == null || user.adminId != adminId) {
    throw NotFoundException('User $id not found'); // 404, not 403
  }
  return user;
}

// controllers/user_controller.dart
final user = await _service.getById(req.auth.id, req.pathParameters.get(idParam));
```

`update` and `delete` call `getById` first, and `list` uses `findAllByAdmin`. Add unit tests for both "mine" and "someone else's" (see `user_service_test.dart`).

### Recipe E: a new kind of account

A role is a table here, so a new one (for example `editor`) means: a new `@Table` + migration, an entity, a repository, a new `Account` subclass returning the new `Role` value, a branch in `AuthService.login` / `me`, and `ensureEmailFree` checking the new table too. Then add the value to the `Role` schema `enum` in `lib/src/docs/openapi_spec.dart` and protect routes with `requireRole(Role.editor)`. `requireRole` checks **one exact role**; add a `Set<Role>` variant if you need "editor or admin".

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
3. Integration test (`test/integration/`): the endpoint returns 401 without a token, 403 with a `user` token (if admin-only), and 2xx with the right token. If data is owned, also check that another admin gets 404. See `users_api_test.dart` for the `login()` / `createUser()` helpers.
4. Update the operation in `lib/src/docs/openapi_spec.dart` (`security` + 401/403 responses) and the summary table in `README.md` (Auth column).

---

## 4. The first admin

Anyone can create an admin with `POST /api/v1/auth/register`. A fresh deployment can also get one from config: at startup, `bootstrapAdmin` (in `app.dart`) runs:

- If an admin already exists, nothing happens.
- If `ADMIN_EMAIL` and `ADMIN_PASSWORD` are set, a new admin is created. If that email already belongs to a **user**, no admin is created and the startup log warns (an account can't be in both tables).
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
- **Services:** `test/unit/auth_service_test.dart` and `user_service_test.dart` use `FakeAdminRepository` + `FakeUserRepository` + `FakePasswordHasher`.
- **Tokens:** `test/unit/token_service_test.dart`.
- **End to end:** `test/integration/users_api_test.dart` bootstraps an admin with `bcryptCost: 4` and logs in through the real endpoint.

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| `401 Missing bearer token` | No `Authorization` header, or it doesn't start with `Bearer ` |
| `401 Invalid token` | Copied incompletely, signed with another `JWT_SECRET`, or the server's secret changed |
| `401 Token expired` | Call `POST /auth/refresh` with the refresh token, or log in again |
| `401 Invalid refresh token` | The refresh token was already used (rotation), logged out, or never existed: log in again. Clients must save the **new** refresh token after every refresh |
| `401 Invalid email or password` for a user created before v002 | Placeholder hash `'!'`: their admin must set a password for that user |
| `403 Requires the admin role` | The token belongs to a `user` (a row of `users`). Only admins can call `/api/v1/users` |
| `404 User N not found` for a user that exists | It belongs to another admin |
| 500 with `ContextProperty value not found` in the log | `req.auth` was read on a route without `authenticate`, or `requireRole` was registered before it |
| Startup fails: `JWT_SECRET must be at least 32 characters` | Use a longer secret |
| Nobody can log in on a fresh database | Set `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `.env` and restart |
