# API endpoints

Base URL (local): `http://127.0.0.1:8080`

Interactive docs: <http://127.0.0.1:8080/docs> (Swagger UI over `/openapi.json`).

Ready-to-run requests for the VS Code **REST Client** extension (`humao.rest-client`) are in [http/](http/), one file per area (`01-health` … `06-routing-misc`). Each file starts with a **"Login as admin"** request: send it first, and the other requests in that file reuse its token. Then click **Send Request** above any request. Files with a "Run TOP TO BOTTOM" note chain values (ids, emails, tokens) from earlier requests.

| Method | Path | Auth | Success | Errors |
| --- | --- | --- | --- | --- |
| GET | `/health` | none | 200 | 503 |
| GET | `/docs` | none | 200 (HTML, Swagger UI) | — |
| GET | `/openapi.json` | none | 200 (OpenAPI 3.1) | — |
| POST | `/api/v1/auth/login` | none | 200 | 400, 401, 422 |
| GET | `/api/v1/auth/me` | any token | 200 | 401 |
| POST | `/api/v1/auth/register` | admin token | 201 | 400, 401, 403, 409, 422 |
| GET | `/api/v1/users` | any token | 200 | 401 |
| GET | `/api/v1/users/:id` | any token | 200 | 400, 401, 404 |
| POST | `/api/v1/users` | admin token | 201 | 400, 401, 403, 409, 422 |
| PUT / PATCH | `/api/v1/users/:id` | admin token | 200 | 400, 401, 403, 404, 409, 422 |
| DELETE | `/api/v1/users/:id` | admin token | 204 | 400, 401, 403, 404, 409 |

## Conventions

- **Content type:** requests and responses use `application/json`.
- **Success envelope:** `{"data": ...}`. A `204` response has no body.
- **Error envelope:** `{"error": {"status": <int>, "message": <string>, "details"?: <object>}}`.
- **Auth:** send `Authorization: Bearer <accessToken>` (from `POST /api/v1/auth/login`). See [Authentication](#authentication).
- **Roles:** `user` can log in and read users; `admin` can also create, update and delete users and register accounts. There is no public sign-up.
- **Request ID:** every response has an `x-request-id` header. If you send `x-request-id`, the server reuses your value.
- **CORS:** `OPTIONS` preflight returns `204`; `authorization` and `content-type` are allowed request headers. The allowed origin is `CORS_ORIGIN` (default `*`).
- **Dates:** ISO-8601 in UTC, for example `2026-12-06T17:35:47.171741Z`.
- **`:id`:** must be an integer. `/api/v1/users/abc` returns `400`.

### Common errors

| Status | When | Example `message` |
| --- | --- | --- |
| 400 | Empty body, invalid JSON, body is not an object, or non-integer `:id` | `Request body is not valid JSON`, `Malformed request: Invalid radix-10 number` |
| 401 | Missing, invalid or expired token; wrong login | `Missing bearer token`, `Invalid token`, `Token expired`, `Invalid email or password` |
| 403 | Valid token, but the action needs the admin role | `Requires the admin role` |
| 404 | Unknown resource or route | `User 7 not found`, `Route /nope not found` |
| 405 | Known path, method not allowed (no body) | — |
| 409 | Email already in use, or removing the last admin | `Email ada@x.io is already in use`, `Cannot remove the last admin` |
| 422 | Validation failed: `details` maps field → message | `Validation failed` |
| 500 | Unexpected server error (details are logged, not returned) | `Internal server error` |

---

## Health

### `GET /health`

Public. Checks that the server is up and PostgreSQL answers (`SELECT 1`).

#### 200

```json
{ "status": "ok", "database": "up", "uptimeSeconds": 42 }
```

#### 503

The database is unreachable.

```json
{
  "error": {
    "status": 503,
    "message": "Database unavailable",
    "details": { "status": "degraded", "database": "down", "uptimeSeconds": 42 }
  }
}
```

---

## Authentication

Access tokens are JWTs signed with HS256 (`JWT_SECRET`). They are valid for `JWT_TTL_MINUTES` (default 60) and carry the user id (`sub`), `email` and `role`. There is no refresh token: log in again when a token expires. A role change takes effect on the user's next login.

The first admin is created at server startup from `ADMIN_EMAIL` / `ADMIN_PASSWORD` (`.env`) if no admin exists yet. Passwords are stored as bcrypt hashes (`BCRYPT_COST`, default 10) and are never returned by the API.

### `POST /api/v1/auth/login`

Public.

#### Body

| Field | Required | Rules |
| --- | --- | --- |
| `email` | yes | valid email (case-insensitive) |
| `password` | yes | 1–72 characters |

```bash
curl -X POST http://127.0.0.1:8080/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email": "admin@example.com", "password": "admin12345"}'
```

#### 200

```json
{
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "tokenType": "Bearer",
    "expiresIn": 3600,
    "user": {
      "id": 1,
      "name": "Admin",
      "email": "admin@example.com",
      "role": "admin",
      "createdAt": "2026-12-06T18:43:41.951Z",
      "updatedAt": null
    }
  }
}
```

`expiresIn` is in seconds.

#### 401

Wrong password or unknown email. Both return the same message and take about the same time, so the response doesn't reveal which emails exist.

```json
{ "error": { "status": 401, "message": "Invalid email or password" } }
```

### `GET /api/v1/auth/me`

Any valid token. Returns the caller as a [User object](#user-object).

#### 200

`{"data": <User>}`

#### 401

`Missing bearer token`, `Invalid token`, `Token expired`, or `User no longer exists` (the user was deleted after the token was issued).

### `POST /api/v1/auth/register`

**Admin token required.** Creates an account (there is no public sign-up). It takes the same body and gives the same responses as [`POST /api/v1/users`](#post-apiv1users).

```bash
curl -X POST http://127.0.0.1:8080/api/v1/auth/register \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": "Ada", "email": "ada@x.io", "password": "ada-pass-123", "role": "user"}'
```

#### Responses

**201** with `{"data": <User>}`. **401** without a token. **403** when the caller is not an admin. **409** when the email is taken. **422** for invalid fields.

---

## Users

All `/api/v1/users` endpoints need a token. Reads accept any role; writes need `admin`.

### User object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | Generated by the database |
| `name` | string | 1–100 characters after trimming |
| `email` | string | Valid email, at most 254 characters, stored in lowercase, unique |
| `role` | `"user"` or `"admin"` | |
| `createdAt` | string (date-time) | Set on create |
| `updatedAt` | string (date-time) or `null` | Set on every update |

The password and its hash are never included.

### `GET /api/v1/users`

Any token. Lists all users, ordered by `id` ascending.

#### 200

```json
{
  "data": [
    {
      "id": 1,
      "name": "Admin",
      "email": "admin@example.com",
      "role": "admin",
      "createdAt": "2026-12-06T18:43:41.951Z",
      "updatedAt": null
    }
  ]
}
```

### `GET /api/v1/users/:id`

Any token.

**200** with `{"data": <User>}`. **404** with `{"error": {"status": 404, "message": "User 1 not found"}}`.

### `POST /api/v1/users`

Admin token. Creates a user.

#### Body (create user)

| Field | Required | Rules |
| --- | --- | --- |
| `name` | yes | string, at most 100 characters, not blank. Surrounding whitespace is trimmed. |
| `email` | yes | valid email, at most 254 characters. Converted to lowercase. |
| `password` | yes | 8–72 characters. Stored as a bcrypt hash. |
| `role` | no | `"user"` (default) or `"admin"` |

Unknown keys are ignored.

```bash
curl -X POST http://127.0.0.1:8080/api/v1/users \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": " Ada ", "email": "ADA@x.io", "password": "ada-pass-123"}'
```

#### 201

```json
{
  "data": {
    "id": 2,
    "name": "Ada",
    "email": "ada@x.io",
    "role": "user",
    "createdAt": "2026-12-06T18:45:02.171741Z",
    "updatedAt": null
  }
}
```

#### 403

`{"error": {"status": 403, "message": "Requires the admin role"}}`

#### 409

`{"error": {"status": 409, "message": "Email ada@x.io is already in use"}}`

#### 422

```json
{
  "error": {
    "status": 422,
    "message": "Validation failed",
    "details": {
      "password": "Value must be greater than or equal to 8 characters long",
      "role": "Role must be one of: user, admin"
    }
  }
}
```

### `PUT /api/v1/users/:id` and `PATCH /api/v1/users/:id`

Admin token. Partial update; both methods behave the same.

**Body:** any subset of `name`, `email`, `password`, `role` (same rules as create), with at least one of them. Sending `password` replaces the user's password.

```bash
curl -X PATCH http://127.0.0.1:8080/api/v1/users/2 \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": "Ada L.", "role": "admin"}'
```

#### Responses (update)

- **200** with `{"data": <User>}`.
- **422** for an empty body `{}` (`details.body`: `Provide at least one of: name, email, password, role`).
- **404** when the user does not exist.
- **409** when the new email belongs to another user, or when demoting the last admin (`Cannot remove the last admin`).

### `DELETE /api/v1/users/:id`

Admin token.

- **204:** deleted, no body.
- **404:** `{"error": {"status": 404, "message": "User 2 not found"}}`
- **409:** `{"error": {"status": 409, "message": "Cannot remove the last admin"}}`
