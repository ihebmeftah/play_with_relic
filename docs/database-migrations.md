# Database migrations with `package:orm`

This guide explains how the database schema is versioned and how to change it safely: add a table or column, or make a change the ORM can't write for you (NOT NULL on existing rows, rename, drop, type change).

The ORM is [`package:orm`](https://github.com/medz/dart-orm), pinned at `6.0.0-beta.12`. It is a pre-release, so re-check this guide after upgrading. The package's own reference is `doc/migrations.md` inside the package (`~/.pub-cache/hosted/pub.dev/orm-6.0.0-beta.12/doc/migrations.md`).

Everything below was checked in a dry run against PostgreSQL 17, including the error messages.

## The pieces

```text
lib/src/models/models.dart              you edit: @Table classes (UserRow)
        │  make gen-orm
        ▼
lib/src/database/app_database.db.dart        GENERATED: typed client (db.users...)
lib/src/database/app_database.snapshot.dart  GENERATED: schema as the models describe it NOW
        │  make migration-draft (or by hand)
        ▼
lib/src/database/migrations/vNNN_name.dart   you review + commit: SQL steps + frozen schema + fingerprint
lib/src/database/migrations/history.dart     you append: ordered list of all migrations
        │  migrateDatabase(db) at startup (and in integration tests)
        ▼
PostgreSQL: your tables + the _orm_migrations table (one row per applied migration)
```

| Term | Meaning |
| --- | --- |
| **Snapshot** | The full schema (tables, columns, types, nullability, unique, FKs, literal defaults) as a Dart constant `frozenSchema`. |
| **Migration** | One file with a `version`, a `name`, the SQL `steps`, and a **copy** of the snapshot after those steps. It doesn't depend on your current models, so it never changes when they do. |
| **Fingerprint** | A SHA-256 hash of version + name + SQL + snapshot, saved as `reviewedFingerprint`. If anyone edits the file afterwards, the app refuses to start. |
| **History** | `history.dart`: the migrations in order. Append-only. |

Current history:

| Version | File | What it does |
| --- | --- | --- |
| 1 | `v001_initial.dart` | Creates `users` (drafted) |
| 2 | `v002_add_auth_to_users.dart` | Adds `password_hash` (NOT NULL) and `role` (default `'user'`). Hand-written, see [section 4](#4-changes-the-orm-cant-draft-hand-written-migration) |
| 3 | `v003_split_admins_from_users.dart` | Creates `admins`, moves `role = 'admin'` rows there, drops `users.role`, adds `users.admin_id` (NOT NULL, FK → `admins`, cascade). Existing users go to the oldest admin (deleted if there is none). Hand-written |
| 4 | `v004_add_refresh_tokens.dart` | Creates `refresh_tokens` (hash, `admin_id`/`user_id` FKs with cascade, expiry, revocation). Drafted |
| 5 | `v005_add_departments.dart` | Creates `departments` (`admin_id` FK, cascade) and adds nullable `users.department_id` (FK, `ON DELETE SET NULL`). Drafted |
| 6 | `v006_add_projects.dart` | Creates `projects` (`admin_id` FK cascade; nullable `department_id` → departments and `lead_id` → users, both `ON DELETE SET NULL`). Drafted |
| 7 | `v007_add_tasks.dart` | Creates `tasks` (`admin_id` FK cascade; nullable `project_id` → projects `ON DELETE CASCADE`, nullable `assignee_id` → users `ON DELETE SET NULL`). Drafted |
| 8 | `v008_add_messages.dart` | Creates `messages` (`org_admin_id` → admins, sender/recipient `*_admin_id` / `*_user_id` FKs, all `ON DELETE CASCADE`; `conversation_key`; nullable `read_at`). Drafted |
| 9 | `v009_add_user_status.dart` | Adds `users.is_active BOOLEAN NOT NULL DEFAULT TRUE` and nullable `users.last_seen_at TIMESTAMPTZ`. Drafted |
| 10 | `v010_add_sessions_and_avatars.dart` | Creates `sessions` (`admin_id`/`user_id` FKs with cascade, user agent, IP, location, activity, expiry, revocation). **Deletes existing refresh tokens** (everyone signs in again once), then adds `refresh_tokens.session_id BIGINT NOT NULL` (FK → `sessions`, cascade). Adds nullable `admins.avatar` / `users.avatar`. Hand-written |
| 11 | `v011_add_user_permissions.dart` | Adds `users.permissions TEXT NOT NULL DEFAULT 'inbox'` (comma-separated `Permission` keys; existing users get `inbox`). Drafted |
| 12 | `v012_add_attachments.dart` | Creates `attachments` (files and voice notes of projects, tasks and messages) and adds `messages.deleted_at` |
| 13 | `v013_add_meetings.dart` | Creates `meetings` and `meeting_attendees` (required / optional people) |

## 1. What happens at startup

`bin/play_with_relic.dart` calls `migrateDatabase(database)` before serving. The integration tests call it in `setUpAll`. It runs `MigrationRunner(db.database, history).apply()`, which:

1. Takes a PostgreSQL **advisory lock**, so two app instances starting together don't both migrate.
2. Creates `_orm_migrations` if it doesn't exist.
3. Checks that every row already in `_orm_migrations` matches the same entry in `history.dart`: version, name and fingerprint.
4. Runs the **pending** migrations in order.
5. Compares the **real database catalog** with the snapshot of the last migration: columns, types, nullability, primary key, identity, unique, foreign keys and defaults.
6. Commits everything in **one transaction**. If any step fails, nothing is applied.

It is idempotent: with nothing pending, it only verifies. To see what is applied:

```bash
make db-psql
# then:  SELECT version, name FROM _orm_migrations ORDER BY version;
```

---

## 2. The rules

1. **Never edit a migration that was applied anywhere** (your machine, a teammate's, CI, production). Fix mistakes with a **new** migration. The fingerprint enforces this.
2. **Never edit the generated files** (`app_database.db.dart`, `app_database.snapshot.dart`). Change `models.dart` and run `make gen-orm`.
3. **Always review the SQL** before committing a migration, including drafted ones. Ask yourself what happens to the rows that already exist.
4. **`FROM` is always the latest migration** in `history.dart`, currently `v013_add_meetings`.
5. **Don't change the schema by hand** (pgAdmin, psql) on a database the app manages. The catalog check will refuse to start the app.
6. There are **no down migrations**. To undo something, write a new migration that reverses it.
7. **Add new fields at the end of the `@Table` class.** `ALTER TABLE ... ADD COLUMN` appends the column at the end of the real table, and the generated client decodes rows by position (`row[0]`, `row[1]`, ...). Keeping the model in the same order as the table avoids surprises. The catalog check itself matches columns by name.

---

## 3. Changes the ORM can draft

`make migration-draft` writes the SQL for you **only** for:

- a **new table** (including its FKs to existing tables)
- a **new nullable column** on an existing table
- a **new column with a literal default** (`@Column(defaultValue: 0)`, `'user'`, `true`), as long as it isn't unique, a primary key or an FK

### Worked example: add `users.last_login_at`

**Step 1. Edit the model** in `lib/src/models/models.dart`:

```dart
  @Column(defaultValue: 'user') required final String role,

  /// Set on every successful login.
  @Column(name: 'last_login_at') final DateTime? lastLoginAt,
});
```

Use snake_case column names with `@Column(name: ...)`. `DateTime` becomes `TIMESTAMPTZ`. There is no `now()` default: the repository sets the value.

**Step 2. Regenerate the client and snapshot:**

```bash
make gen-orm
```

**Step 3. Draft the migration** (next version, a snake_case name, and the latest migration as `FROM`):

```bash
make migration-draft V=3 NAME=add_last_login_at FROM=v002_add_auth_to_users
# Drafted lib/src/database/migrations/v003_add_last_login_at.dart.
```

The tool never overwrites an existing file. It reads only the `frozenSchema` constants and doesn't run your code.

**Step 4. Review it.** The interesting part of the generated file:

```dart
final migration = Migration(
  version: 3,
  name: "add_last_login_at",
  engine: Engine.postgresql,
  steps: ["ALTER TABLE \"users\" ADD COLUMN \"last_login_at\" TIMESTAMPTZ"],
  snapshot: frozenSchema,
  reviewedFingerprint:
      "2295eb6720ee676a8a3d64bedf9a6a78d39ef59eae874fe81c9c0db820acd05a",
);
```

Check that the SQL does what you want and is safe for existing rows. Here, existing users get `NULL`, which is fine.

**Step 5. Register it** in `lib/src/database/migrations/history.dart`:

```dart
import 'v001_initial.dart' as v001;
import 'v002_add_auth_to_users.dart' as v002;
import 'v003_add_last_login_at.dart' as v003;

final history = MigrationHistory(
  engine: Engine.postgresql,
  migrations: [v001.migration, v002.migration, v003.migration],
);
```

**Step 6. Update the layers above**, as for any model change:

- entity (`entities/user.dart`) and its mapping in the repository (`extension on UserRow { User toEntity() }`)
- repository `create`/`update` calls if the column must be written. A new **required** model field breaks `db.users.create(...)` until you pass it.
- response DTO and Swagger spec (`lib/src/docs/openapi_spec.dart`), if clients should see it
- `test/support/fake_user_repository.dart`

**Step 7. Generate, check, run:**

```bash
make gen          # gen-orm + freezed/json (if entities or DTOs changed)
dart analyze      # No issues found!
dart test         # integration tests apply v003 to the test DB
make serve        # applies v003 to the dev DB
```

---

## 4. Changes the ORM can't draft: hand-written migration

The drafter refuses anything that could lose data or that existing rows might violate. In that case it stops with a message and writes no file:

```text
$ make migration-draft V=3 NAME=add_phone FROM=v002_add_auth_to_users
Adding users.phone requires explicit SQL for its constraints or existing rows.
make: *** [migration-draft] Error 65
```

| Change | Drafter says | Typical SQL to write |
| --- | --- | --- |
| New NOT NULL column without default | `Adding users.x requires explicit SQL for its constraints or existing rows.` | add nullable → `UPDATE` a value → `SET NOT NULL` (like v002) |
| New unique / FK-with-default column | same | add column → fill unique values → `ADD CONSTRAINT ... UNIQUE` |
| Rename a column | `Dropping or renaming users.x requires explicit SQL.` | `ALTER TABLE "users" RENAME COLUMN "a" TO "b"` |
| Drop a column | same | `ALTER TABLE "users" DROP COLUMN "x"` (data is lost) |
| Rename / drop a table | `Dropping or renaming table x requires explicit SQL.` | `ALTER TABLE ... RENAME TO ...` / `DROP TABLE ...` |
| Change type, nullability, unique, identity | `Changing users.x requires explicit SQL.` | `ALTER COLUMN ... TYPE ... USING ...`, `SET/DROP NOT NULL`, ... |
| New tables that reference each other | `Cyclic new-table references require explicit SQL.` | create both, then `ADD CONSTRAINT ... FOREIGN KEY` |

The ORM never guesses a rename. If you rename a field in `models.dart`, the drafter sees a dropped column plus a new one and refuses.

### Worked example: add `users.phone` as NOT NULL

**Step 1. Edit the model and regenerate**, as in section 3:

```dart
  @Column(name: 'phone') required final String phone,
```

```bash
make gen-orm
```

**Step 2. Create `lib/src/database/migrations/v003_add_phone.dart` by hand.** The structure is the same as `v002_add_auth_to_users.dart`:

- the header comment saying why it is hand-written
- `const frozenSchema = ...`: copy it **from `app_database.snapshot.dart`**, which now describes the new schema. It must be the complete schema after the migration, every table and not only the changed one.
- `const migrationSteps = [...]`: your SQL, one statement per string, with identifiers in double quotes
- `final migration = Migration(...)`, with a placeholder fingerprint for now

```dart
// Reviewed history: do not edit after application. Add a new migration instead.
// Hand-written: users.phone is NOT NULL without a default, and users may
// already exist. Existing rows get '' until they are updated.
import 'package:orm/database.dart';
import 'package:orm/migration.dart';
import 'package:orm/schema.dart';

const frozenSchema = SchemaSnapshot(
  engine: Engine.postgresql,
  tables: [
    // ... copied verbatim from app_database.snapshot.dart ...
  ],
);

const migrationSteps = [
  'ALTER TABLE "users" ADD COLUMN "phone" TEXT',
  "UPDATE \"users\" SET \"phone\" = '' WHERE \"phone\" IS NULL",
  'ALTER TABLE "users" ALTER COLUMN "phone" SET NOT NULL',
];

final migration = Migration(
  version: 3,
  name: 'add_phone',
  engine: Engine.postgresql,
  steps: migrationSteps,
  snapshot: frozenSchema,
  reviewedFingerprint: 'TODO',
);
```

The final schema must match `frozenSchema` exactly. For example, if the snapshot has no default for `phone`, don't leave a `DEFAULT` on the column. Otherwise the catalog check fails at startup.

**Step 3. Compute the fingerprint.** Create a throwaway script, `tool/migration_fingerprint.dart`. Give it the same version and name as the migration:

```dart
import 'package:orm/database.dart';
import 'package:orm/migration.dart';
import 'package:play_with_relic/src/database/migrations/v003_add_phone.dart'
    as m;

void main() => print(
  migrationFingerprint(
    version: 3,
    name: 'add_phone',
    engine: Engine.postgresql,
    steps: m.migrationSteps,
    snapshot: m.frozenSchema,
  ),
);
```

```bash
dart run tool/migration_fingerprint.dart
# d3c00c7384b6...  → paste it as the literal reviewedFingerprint
rm tool/migration_fingerprint.dart
```

The script imports only the migration file, so it runs even while repositories don't compile yet after the model change. The same script reproduces v002's saved fingerprint, which is how you can check it is correct. Always paste the hash as a **literal** string. Never compute it at startup: that would disable the protection.

**Step 4. Register it in `history.dart` and update the layers above**, as in section 3, steps 5–7.

**Step 5. Test it on real data shapes.** The integration tests start from an empty table. Run the migration against a database that has rows, for example your dev DB with `make serve`, to exercise the `UPDATE`.

---

## 5. When something goes wrong

| Error at startup (or in `dart test`) | Cause | Fix |
| --- | --- | --- |
| `Bad state: Migration 3 does not match its reviewed fingerprint.` | The file changed after its fingerprint was computed (SQL, snapshot, name or version) | If it was **never applied** anywhere: recompute the fingerprint (section 4, step 3). If it **was applied**: revert your edit and write a new migration |
| `Applied migration history differs from the reviewed Dart definitions.` | The DB recorded a different version, name or fingerprint than `history.dart` (an applied migration was edited and re-fingerprinted, or entries were reordered) | Restore the original file from git. In dev only, you can instead reset the DB (below) |
| `Database contains migrations absent from the registered history.` | The DB was migrated by a newer branch, for example a migration you removed or haven't pulled | Check out or pull the branch that has it. In dev: reset |
| `Migration snapshot differs from database catalog: users (column count or missing table).` | The real table doesn't match the last snapshot: a manual change in pgAdmin or psql, or a hand-written migration whose SQL doesn't produce its `frozenSchema` | Undo the manual change, or fix the migration if it isn't applied anywhere yet. In dev: reset |
| `Migration versions must be strictly increasing.` | `history.dart` is out of order, or two branches both added the same version | Renumber **your unapplied** migration to the next free version (new file name + `version` + new fingerprint) |
| Drafter: `... requires explicit SQL ...` | The change isn't automatic | Section 4 |
| Repository doesn't compile after `make gen-orm` | A new required model field must be passed to `db.users.create(...)` | Update the repository and entity mapping |

### Two branches, two migrations

If you and a teammate both add `v003` on different branches, the second one to merge must:

1. Delete their own `v003` (never the one already merged).
2. Re-run `make gen-orm`, then draft (or hand-write) it as `v004` with `FROM=` the merged `v003`.
3. Reset their dev DB if they had already applied their old `v003`.

### Resetting the dev database

```bash
make db-reset   # docker compose down -v: DELETES ALL DATA (dev and test DBs, pgAdmin)
make db-up      # fresh Postgres; the init script recreates the test DB
make serve      # applies every migration from v001
```

Never do this in production. There, fix forward with a new migration and take a backup before deploying any migration that drops or rewrites data.

---

## Quick reference

```bash
# 1. edit lib/src/models/models.dart
make gen-orm
make migration-draft V=<next> NAME=<snake_name> FROM=<latest vNNN_file>
#    refused?  → hand-write vNNN_name.dart + compute fingerprint (section 4)
# 2. review the SQL, append to migrations/history.dart
# 3. update entity / repository / DTO / Swagger / fake repo
make gen && dart analyze && dart test
make serve
```
