# API endpoints

Base URL (local): `http://127.0.0.1:8080`

Interactive docs: <http://127.0.0.1:8080/docs> (Swagger UI over `/openapi.json`). Log in with `POST /api/v1/auth/login`, click **Authorize** and paste the `accessToken` to call protected routes. How auth works: [docs/authentication-and-authorization.md](docs/authentication-and-authorization.md).

| Method | Path | Auth | Success | Errors |
| --- | --- | --- | --- | --- |
| GET | `/health` | none | 200 | 503 |
| GET | `/docs` | none | 200 (HTML, Swagger UI) | — |
| GET | `/openapi.json` | none | 200 (OpenAPI 3.1) | — |
| POST | `/api/v1/auth/login` | none | 200 | 400, 401, 403, 422 |
| GET | `/api/v1/auth/me` | any token | 200 | 401 |
| POST | `/api/v1/auth/register` | none | 200 | 400, 409, 422 |
| POST | `/api/v1/auth/refresh` | none (refresh token in body) | 200 | 400, 401, 422 |
| POST | `/api/v1/auth/logout` | none (refresh token in body) | 204 | 400, 422 |
| GET | `/api/v1/users?page=&pageSize=&departmentId=` | admin token | 200 | 400, 401, 403, 422 |
| GET | `/api/v1/users/:id` | admin token | 200 | 400, 401, 403, 404 |
| POST | `/api/v1/users` | admin token | 201 | 400, 401, 403, 409, 422 |
| PUT / PATCH | `/api/v1/users/:id` | admin token | 200 | 400, 401, 403, 404, 409, 422 |
| DELETE | `/api/v1/users/:id` | admin token | 204 | 400, 401, 403, 404 |
| GET | `/api/v1/departments` | admin token | 200 | 401, 403 |
| GET | `/api/v1/departments/:id` | admin token | 200 | 400, 401, 403, 404 |
| POST | `/api/v1/departments` | admin token | 201 | 400, 401, 403, 409, 422 |
| PUT / PATCH | `/api/v1/departments/:id` | admin token | 200 | 400, 401, 403, 404, 409, 422 |
| DELETE | `/api/v1/departments/:id` | admin token | 204 | 400, 401, 403, 404 |
| GET | `/api/v1/projects?page=&pageSize=&status=&priority=&departmentId=&search=` | admin token | 200 | 400, 401, 403, 422 |
| GET | `/api/v1/projects/:id` | admin token | 200 | 400, 401, 403, 404 |
| POST | `/api/v1/projects` | admin token | 201 | 400, 401, 403, 422 |
| PUT / PATCH | `/api/v1/projects/:id` | admin token | 200 | 400, 401, 403, 404, 422 |
| DELETE | `/api/v1/projects/:id` | admin token | 204 | 400, 401, 403, 404 |

## Conventions

- **Content type:** requests and responses use `application/json`.
- **Success envelope:** `{"data": ...}`. A `204` response has no body.
- **Error envelope:** `{"error": {"status": <int>, "message": <string>, "details"?: <object>}}`.
- **Auth:** send `Authorization: Bearer <accessToken>` (from `POST /api/v1/auth/login`). See [Authentication](#authentication).
- **Accounts:** admins and users are stored in separate tables (`admins`, `users`); every user belongs to one admin (`adminId`). An email is unique across both tables. The token's `role` claim (`admin` / `user`) says which table the account is in.
- **Access:** `POST /api/v1/auth/register` is public and creates an admin. `/api/v1/users` is admin-only, and an admin only sees and manages **their own** users (another admin's user returns `404`). Users can log in and call `GET /api/v1/auth/me`.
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
| 409 | Email already used by an admin or a user | `Email ada@x.io is already in use` |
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

Access tokens are JWTs signed with HS256 (`JWT_SECRET`). They are valid for `JWT_TTL_MINUTES` (default 60) and carry the account id (`sub`), `email` and `role`. `role` is not a database column: it is `admin` for a row of `admins` and `user` for a row of `users`, and tells the server which table `sub` refers to (ids can repeat across the two tables). Login, register and refresh also return a **refresh token** (valid `REFRESH_TTL_DAYS`, default 30): when a call returns `401`, swap it for a new pair with `POST /api/v1/auth/refresh` and retry; if that fails, log out.

The first admin is created at server startup from `ADMIN_EMAIL` / `ADMIN_PASSWORD` (`.env`) if no admin exists yet. Passwords are stored as bcrypt hashes (`BCRYPT_COST`, default 10) and are never returned by the API.

### `POST /api/v1/auth/login`

Public. Works for admins and users: the server looks the email up in `admins`, then in `users`.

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
    "refreshToken": "q8X1n0...base64url",
    "refreshExpiresIn": 2592000,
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

`expiresIn` and `refreshExpiresIn` are in seconds. Store the `refreshToken` securely: it is the long-lived credential. `user` is an [Account object](#account-object).

### Account object

Returned by login, register and `GET /auth/me`.

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | Row id in `admins` or `users` |
| `name` | string | |
| `email` | string | |
| `role` | `"admin"` or `"user"` | Which table the account is in (not stored) |
| `adminId` | integer | Only for users: the owning admin |
| `createdAt` | string (date-time) | |
| `updatedAt` | string (date-time) or `null` | |
| `avatarUrl` | string or `null` | Profile photo path, relative to the API base (`/api/v1/avatars/<file>`). Team users and inbox contacts carry it too |

#### 401

Wrong password or unknown email. Both return the same message and take about the same time, so the response doesn't reveal which emails exist.

```json
{ "error": { "status": 401, "message": "Invalid email or password" } }
```

### `GET /api/v1/auth/me`

Any valid token (admin or user). Returns the caller as an [Account object](#account-object).

#### 200

`{"data": <Account>}`

#### 401

`Missing bearer token`, `Invalid token`, `Token expired`, or `Account no longer exists` (the account was deleted after the token was issued).

### `POST /api/v1/auth/register`

**Public.** Creates an **admin** account and logs it in. Body: `name`, `email`, `password` (same rules as [`POST /api/v1/users`](#post-apiv1users); `role` is ignored).

```bash
curl -X POST http://127.0.0.1:8080/api/v1/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"name": "Ada", "email": "ada@x.io", "password": "ada-pass-123"}'
```

#### Responses

**200** with `{"data": <AuthToken>}` (same shape as login, `user.role` is `"admin"`). **409** when the email is used by an admin or a user. **422** for invalid fields.

### `POST /api/v1/auth/refresh`

**Public** (the access token may already be expired). Body: `{"refreshToken": "..."}`.

Returns **200** with a new `{"data": <AuthToken>}`: a new access token **and a new refresh token**. Refresh tokens are **single-use** (rotation): the one you sent is revoked, so always save the new one. Send this when a request returns `401` (then retry the request), and when the app starts with a saved session.

**401** `Invalid refresh token` (unknown, already used, or logged out), `Refresh token expired`, or `Account no longer exists`. The client should log out. **422** when `refreshToken` is missing.

```bash
curl -X POST http://127.0.0.1:8080/api/v1/auth/refresh \
  -H 'Content-Type: application/json' \
  -d '{"refreshToken": "q8X1n0..."}'
```

### `POST /api/v1/auth/logout`

**Public.** Body: `{"refreshToken": "..."}`. Ends that token's session and returns **204**: its access token gets 401 from then on. Unknown or already revoked tokens are ignored.

Every login/register opens a **session** (one per browser/device). Refreshes rotate the token inside the same session. Access tokens carry the session id (`sid` claim), and every authenticated request checks that the session is still active.

---

## Account settings

Any signed-in account (admin or user), acting on itself.

### `PATCH /api/v1/auth/me`

Body: `{"name"?, "email"?}`, at least one key (same rules as register). **200** `{"data": Account}`. **409** if the email belongs to another admin or user. **422** on validation errors.

### `POST /api/v1/auth/me/password`

Body: `{"currentPassword", "newPassword"}` (`newPassword`: 8–72 chars). **204**. Every **other** session of the account is signed out; the calling one stays signed in. **422** with `details.currentPassword` for a wrong current password, and `details.newPassword` if it is unchanged or invalid.

### `PUT /api/v1/auth/me/avatar` · `DELETE /api/v1/auth/me/avatar`

`PUT`: `multipart/form-data` with one file field named `file`. PNG, JPEG, WebP or GIF (checked from the bytes), at most 2 MiB.
- **200** `{"data": Account}` with the new `avatarUrl`; the old file is deleted.
- **422** `details.file` when it is not one of these images.
- **413** when the file is too large; **400** when there is no file; **415** when the body is not multipart.

`DELETE` removes the photo: **200** `{"data": Account}` with `avatarUrl: null`.

### `GET /api/v1/avatars/:file`

**Public.** The image bytes. Names are random and change on every upload, so the response is cacheable forever. **404** for an unknown file.

### Session object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | |
| `current` | boolean | The session making this request |
| `online` | boolean | Has the realtime socket open right now |
| `device` | object | `{label: "Chrome on macOS", browser, os, type: "desktop" \| "mobile" \| "tablet" \| "unknown"}`, parsed from the user agent |
| `ipAddress` | string or `null` | From the latest sign-in or refresh |
| `location` | string or `null` | `"Paris, France"` (when `GEOIP_LOOKUP` is on), `"Local network"` for private IPs, `null` when unknown |
| `createdAt` | string (date-time) | Sign-in time |
| `lastActiveAt` | string (date-time) | Last request (to the minute) or refresh |

### `GET /api/v1/auth/sessions`

**200** `{"data": [Session]}`: the account's active sessions, the current one first, then the most recently active.

### `DELETE /api/v1/auth/sessions/:id`

Force logout of one device. **204**: that session's access token gets 401, its refresh token is refused, and its socket gets `{"type": "sessionRevoked"}` and then closes with **4410**. **400** for the current session (use logout). **404** if it is not one of the caller's active sessions.

### `DELETE /api/v1/auth/sessions`

Signs out every session except the current one. **200** `{"data": {"revoked": 2}}`.

Socket (`/api/v1/inbox/ws`): `{"type": "sessions", "data": {"reason": "created" | "revoked", "device", "location"}}` tells the account's open apps that its session list changed. `created` means a new sign-in on another device.

---

## Users

All `/api/v1/users` endpoints need an **admin** token (`403 Requires the admin role` for a user token). Each admin works only on the users they own: other admins' users are invisible and return `404`.

### User object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | Generated by the database |
| `name` | string | 1–100 characters after trimming |
| `email` | string | Valid email, at most 254 characters, stored in lowercase, unique across admins and users |
| `adminId` | integer | The owning admin (the one who created the user) |
| `departmentId` | integer or `null` | One of the admin's departments, or none |
| `createdAt` | string (date-time) | Set on create |
| `updatedAt` | string (date-time) or `null` | Set on every update |

The password and its hash are never included.

### `GET /api/v1/users`

Lists the caller's users, ordered by `id` ascending, **one page at a time**.

| Query | Default | Rules |
| --- | --- | --- |
| `page` | `1` | integer ≥ 1 |
| `pageSize` | `20` | integer 1–100 |
| `departmentId` | none | only users of this department |

A non-integer value returns **400**; an out-of-range one **422** (`details.page` / `details.pageSize`). A page past the end returns an empty `data`.

Every user object also carries its status: `isActive` (`false` = deactivated by the admin), `lastSeenAt` (last time connected to the app over the realtime socket, saved when they connect and disconnect; `null` = never) and `online` (an open socket right now).

#### 200

```json
{
  "data": [
    {
      "id": 1,
      "name": "Ada",
      "email": "ada@x.io",
      "adminId": 1,
      "departmentId": 2,
      "createdAt": "2026-12-06T18:43:41.951Z",
      "updatedAt": null,
      "isActive": true,
      "lastSeenAt": "2026-12-22T09:12:04.000Z",
      "online": false
    }
  ],
  "meta": { "page": 1, "pageSize": 20, "total": 1, "totalPages": 1 }
}
```

### `GET /api/v1/users/:id`

**200** with `{"data": <User>}`. **404** with `{"error": {"status": 404, "message": "User 1 not found"}}` when the user doesn't exist or belongs to another admin.

### `POST /api/v1/users`

Creates a user owned by the caller.

#### Body (create user)

| Field | Required | Rules |
| --- | --- | --- |
| `name` | yes | string, at most 100 characters, not blank. Surrounding whitespace is trimmed. |
| `email` | yes | valid email, at most 254 characters. Converted to lowercase. |
| `password` | yes | 8–72 characters. Stored as a bcrypt hash. |
| `departmentId` | no | integer, one of the caller's departments, or `null`. Another admin's or unknown → **422** `details.departmentId` |

Unknown keys (including `role` and `adminId`) are ignored.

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
    "adminId": 1,
    "createdAt": "2026-12-06T18:45:02.171741Z",
    "updatedAt": null
  }
}
```

#### 403

`{"error": {"status": 403, "message": "Requires the admin role"}}`

#### 409

`{"error": {"status": 409, "message": "Email ada@x.io is already in use"}}` (used by an admin or a user)

#### 422

```json
{
  "error": {
    "status": 422,
    "message": "Validation failed",
    "details": {
      "password": "Value must be greater than or equal to 8 characters long"
    }
  }
}
```

### `PUT /api/v1/users/:id` and `PATCH /api/v1/users/:id`

Partial update; both methods behave the same. The owner can't be changed.

**Body:** any subset of `name`, `email`, `password`, `departmentId` (same rules as create) and `isActive` (boolean), with at least one of them. Sending `password` replaces the user's password; `"departmentId": null` removes the user from their department (an absent key leaves it unchanged).

`"isActive": false` **deactivates** the user: their refresh tokens are revoked, their access token is rejected (401) from the next request, every open app gets `{"type": "deactivated"}` on the socket and is closed with **4403**, login answers **403**, and nobody can message them (409). `"isActive": true` lets them sign in again. Their data is kept.

```bash
curl -X PATCH http://127.0.0.1:8080/api/v1/users/2 \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": "Ada L."}'
```

#### Responses (update)

- **200** with `{"data": <User>}`.
- **422** for an empty body `{}` (`details.body`), or a non-boolean `isActive`.
- **404** when the user does not exist or belongs to another admin.
- **409** when the new email is used by another admin or user.

### `DELETE /api/v1/users/:id`

- **204:** deleted, no body.
- **404:** `{"error": {"status": 404, "message": "User 2 not found"}}` (also for another admin's user)

---

## Departments

All `/api/v1/departments` endpoints need an **admin** token. Like users, departments belong to the admin who created them: other admins' departments return `404`. Names are unique per admin.

### Department object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | |
| `name` | string | 1–100 characters after trimming, unique among the admin's departments |
| `description` | string or `null` | at most 500 characters |
| `userCount` | integer | users currently in the department |
| `createdAt` | string (date-time) | |
| `updatedAt` | string (date-time) or `null` | |

### `GET /api/v1/departments`

All of the caller's departments, ordered by name: `{"data": [<Department>]}` (not paginated).

### `GET /api/v1/departments/:id`

**200** `{"data": <Department>}`, **404** if missing or another admin's.

### `POST /api/v1/departments`

Body: `name` (required), `description` (optional, `null` allowed). **201** `{"data": <Department>}`. **409** `Department "Engineering" already exists`. **422** for invalid fields.

```bash
curl -X POST http://127.0.0.1:8080/api/v1/departments \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": "Engineering", "description": "Builds the product"}'
```

### `PUT /api/v1/departments/:id` and `PATCH /api/v1/departments/:id`

Any subset of `name`, `description` (at least one); `"description": null` clears it. **200**, **404**, **409** (name taken), **422**.

### `DELETE /api/v1/departments/:id`

**204**. Its users are **kept**, with `departmentId` set to `null` (`ON DELETE SET NULL`). **404** if missing or another admin's.

## Projects

All `/api/v1/projects` endpoints need an **admin** token. Projects belong to the admin who created them: other admins' projects return `404`.

### Project object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | |
| `name` | string | 1–150 characters after trimming |
| `description` | string or `null` | at most 2000 characters |
| `status` | string | `planning` (default), `active`, `onHold`, `completed`, `cancelled` |
| `priority` | string | `low`, `medium` (default), `high`, `urgent` |
| `startDate` | string (`YYYY-MM-DD`) or `null` | |
| `dueDate` | string (`YYYY-MM-DD`) or `null` | on or after `startDate` |
| `department` | `{id, name}` or `null` | one of the admin's departments; becomes `null` if it is deleted |
| `lead` | `{id, name, email}` or `null` | one of the admin's users; becomes `null` if they are deleted |
| `createdAt` | string (date-time) | |
| `updatedAt` | string (date-time) or `null` | |

### `GET /api/v1/projects`

Paginated, newest first: `{"data": [<Project>], "meta": {page, pageSize, total, totalPages}}`. Query: `page` (default 1), `pageSize` (default 20, max 100), and optional filters combined with AND: `status`, `priority`, `departmentId`, `search` (case-insensitive substring of the name). An unknown `status`/`priority` is **422**.

### `GET /api/v1/projects/:id`

**200** `{"data": <Project>}`, **404** if missing or another admin's.

### `POST /api/v1/projects`

Body: `name` (required); optional `description`, `status`, `priority`, `startDate`, `dueDate`, `departmentId`, `leadId` (write the ids, read back the embedded objects). **201** `{"data": <Project>}`. **422** for invalid fields, an impossible date, `dueDate` before `startDate`, or a `departmentId`/`leadId` that is not the caller's (`{"departmentId": "Department 9 not found"}`).

```bash
curl -X POST http://127.0.0.1:8080/api/v1/projects \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name": "Apollo", "priority": "high", "startDate": "2026-01-10", "dueDate": "2026-03-31", "departmentId": 2, "leadId": 3}'
```

### `PUT /api/v1/projects/:id` and `PATCH /api/v1/projects/:id`

Any subset of the create fields (at least one). `null` clears `description`, `startDate`, `dueDate`, `departmentId`, `leadId`; an absent key is unchanged. The date order is checked against the resulting values. **200**, **404**, **422**.

### `DELETE /api/v1/projects/:id`

**204**. **404** if missing or another admin's.

## Tasks

All `/api/v1/tasks` endpoints need an **admin** token. Tasks belong to the admin who created them: other admins' tasks return `404`. A task belongs to one project or stands alone (`project: null`). `status` is its board column.

### Task object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | |
| `title` | string | 1–200 characters after trimming |
| `description` | string or `null` | at most 2000 characters |
| `status` | string | board column: `todo` (default), `inProgress`, `inReview`, `done` |
| `priority` | string | `low`, `medium` (default), `high`, `urgent` |
| `dueDate` | string (`YYYY-MM-DD`) or `null` | |
| `project` | `{id, name}` or `null` | one of the admin's projects; `null` = standalone. **Deleting the project deletes its tasks** |
| `assignee` | `{id, name, email}` or `null` | one of the admin's users; becomes `null` if they are deleted |
| `createdAt` | string (date-time) | |
| `updatedAt` | string (date-time) or `null` | |

### `GET /api/v1/tasks`

**Not paginated** (a board shows every card): `{"data": [<Task>]}` in board order: priority (urgent first), then due date (earliest first, none last), then newest. Optional filters, combined with AND: `projectId`, `withoutProject=true` (standalone tasks only; ignored when `projectId` is set), `status`, `assigneeId`, `search` (case-insensitive substring of the title). **404** if `projectId` is missing or another admin's; **422** for an unknown `status` or a `withoutProject` other than `true`/`false`.

### `GET /api/v1/tasks/:id`

**200** `{"data": <Task>}`, **404** if missing or another admin's.

### `POST /api/v1/tasks`

Body: `title` (required); optional `description`, `status`, `priority`, `dueDate`, `projectId`, `assigneeId`. **201** `{"data": <Task>}`. **422** for invalid fields, an impossible date, or a `projectId`/`assigneeId` that is not the caller's (`{"projectId": "Project 9 not found"}`).

```bash
curl -X POST http://127.0.0.1:8080/api/v1/tasks \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title": "Design the landing page", "priority": "high", "dueDate": "2026-03-31", "projectId": 7, "assigneeId": 3}'
```

### `PUT /api/v1/tasks/:id` and `PATCH /api/v1/tasks/:id`

Any subset of the create fields (at least one). `null` clears `description`, `dueDate`, `projectId` (the task becomes standalone), `assigneeId`; an absent key is unchanged. Moving a card on the board is `PATCH {"status": "inProgress"}`. **200**, **404**, **422**.

### `DELETE /api/v1/tasks/:id`

**204**. **404** if missing or another admin's.

## Inbox

Direct messages between the accounts of one **workspace**: an admin and all of that admin's users. Every `/api/v1/inbox` REST endpoint needs a token of **either role**. A contact outside the caller's workspace, the caller themselves, or an unknown `:role` returns `404`. Ids repeat across admins and users, so a contact is always `:role` (`admin` | `user`) + `:contactId`.

### Message object

| Field | Type | Notes |
| --- | --- | --- |
| `id` | integer | increases over time |
| `sender` | `{role, id}` | |
| `recipient` | `{role, id}` | |
| `body` | string | 1–4000 characters after trimming |
| `createdAt` | string (date-time) | |
| `readAt` | string (date-time) or `null` | when the recipient saw it; `null` = not seen |

### `GET /api/v1/inbox/conversations`

`{"data": [{"contact": {role, id, name, email, online, lastSeenAt, isActive}, "lastMessage": <Message> | null, "unreadCount": 2}]}`: every contact, most recent conversation first, then contacts never messaged, by name. `online` = connected right now; `lastSeenAt` is set for users only (admins: `null`); `isActive: false` = deactivated user (read-only conversation).

### `GET /api/v1/inbox/unread-count`

`{"data": {"count": 3}}`: messages sent to the caller and not seen yet (the sidebar badge).

### `GET /api/v1/inbox/conversations/:role/:contactId/messages`

Oldest first: `{"data": [<Message>], "meta": {"hasMore": true}}`. Query: `limit` (default 50, max 100; outside → **422**) and `beforeId` (older pages: pass the first id you have). **404** as above.

### `POST /api/v1/inbox/conversations/:role/:contactId/messages`

Body `{"body": "..."}`. **201** `{"data": <Message>}`, also pushed over the WebSocket. **422** for a blank or too long body, **404** as above, **409** when the contact is deactivated.

### `POST /api/v1/inbox/conversations/:role/:contactId/read`

No body. Marks every unseen message the contact sent to the caller as seen. **200** `{"data": {"messageIds": [3, 4], "readAt": "..."}}` (`messageIds` may be empty). If any changed, a `read` event goes out over the WebSocket.

### `GET /api/v1/inbox/ws` (WebSocket)

Any origin. Browsers can't set headers on a WebSocket and a token in the URL would end up in logs, so the client authenticates with its **first frame**:

1. Client → `{"type": "auth", "token": "<accessToken>"}` within 10 s; server → `{"type": "ready", "data": {"role": "admin", "id": 1}}`.
2. A missing, invalid or expired token closes the socket with code **4401**. The server re-checks the token every 30 s, so an access token expiring mid-session also closes with 4401: refresh it and reconnect. A deactivated user is closed with **4403**: sign out, don't reconnect.
3. Server → `{"type": "message", "data": <Message>}` to the recipient **and** the sender (their other tabs).
4. Server → `{"type": "read", "data": {"reader": {role, id}, "sender": {role, id}, "messageIds": [..], "readAt": "..."}}` to both: the sender's "seen" receipts, and the reader's other tabs clear their badges.
5. Server → `{"type": "presence", "data": {"account": {role, id}, "online": false, "lastSeenAt": "..."}}` to the rest of the workspace when an account opens its first socket (online) or closes its last one (offline). `lastSeenAt` is for users only.
6. Server → `{"type": "deactivated"}` then close **4403** when the admin deactivates the user.
7. Client → `{"type": "ping"}`; server → `{"type": "pong"}`.

An account is **online** while it has at least one authenticated socket. Connections are kept in memory: run the API in a single isolate (the default).
