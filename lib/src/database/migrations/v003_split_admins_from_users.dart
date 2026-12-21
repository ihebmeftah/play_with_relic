// Reviewed history: do not edit after application. Add a new migration instead.
// Hand-written: drops users.role and adds a NOT NULL foreign key on a table
// that may already contain rows.
//
// Existing data: rows with role 'admin' move to the new `admins` table
// (same name/email/hash/timestamps, new ids). Remaining users are assigned
// to the oldest admin; if there is no admin at all they are deleted, because
// a user without an owner is not allowed any more.
import 'package:orm/database.dart';
import 'package:orm/migration.dart';
import 'package:orm/schema.dart';

const frozenSchema = SchemaSnapshot(
  engine: Engine.postgresql,
  tables: [
    TableDefinition("admins", [
      ColumnDefinition(
        name: "id",
        field: "id",
        type: ScalarType.integer,
        nullable: false,
        primaryKey: true,
        identity: true,
        unique: false,
      ),
      ColumnDefinition(
        name: "name",
        field: "name",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "email",
        field: "email",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: true,
      ),
      ColumnDefinition(
        name: "created_at",
        field: "createdAt",
        type: ScalarType.dateTime,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "updated_at",
        field: "updatedAt",
        type: ScalarType.dateTime,
        nullable: true,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "password_hash",
        field: "passwordHash",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
    ]),
    TableDefinition("users", [
      ColumnDefinition(
        name: "id",
        field: "id",
        type: ScalarType.integer,
        nullable: false,
        primaryKey: true,
        identity: true,
        unique: false,
      ),
      ColumnDefinition(
        name: "name",
        field: "name",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "email",
        field: "email",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: true,
      ),
      ColumnDefinition(
        name: "created_at",
        field: "createdAt",
        type: ScalarType.dateTime,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "updated_at",
        field: "updatedAt",
        type: ScalarType.dateTime,
        nullable: true,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "password_hash",
        field: "passwordHash",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
      ),
      ColumnDefinition(
        name: "admin_id",
        field: "adminId",
        type: ScalarType.integer,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
        references: ForeignKey("admins", "id", onDelete: "cascade"),
      ),
    ]),
  ],
);

const migrationSteps = [
  "CREATE TABLE \"admins\" (\"id\" BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL, \"name\" TEXT NOT NULL, \"email\" TEXT NOT NULL UNIQUE, \"created_at\" TIMESTAMPTZ NOT NULL, \"updated_at\" TIMESTAMPTZ, \"password_hash\" TEXT NOT NULL)",
  "INSERT INTO \"admins\" (\"name\", \"email\", \"created_at\", \"updated_at\", \"password_hash\") SELECT \"name\", \"email\", \"created_at\", \"updated_at\", \"password_hash\" FROM \"users\" WHERE \"role\" = 'admin' ORDER BY \"id\"",
  "DELETE FROM \"users\" WHERE \"role\" = 'admin'",
  "ALTER TABLE \"users\" DROP COLUMN \"role\"",
  "ALTER TABLE \"users\" ADD COLUMN \"admin_id\" BIGINT REFERENCES \"admins\" (\"id\") ON DELETE CASCADE",
  "UPDATE \"users\" SET \"admin_id\" = (SELECT MIN(\"id\") FROM \"admins\")",
  "DELETE FROM \"users\" WHERE \"admin_id\" IS NULL",
  "ALTER TABLE \"users\" ALTER COLUMN \"admin_id\" SET NOT NULL",
];

final migration = Migration(
  version: 3,
  name: "split_admins_from_users",
  engine: Engine.postgresql,
  steps: migrationSteps,
  snapshot: frozenSchema,
  reviewedFingerprint:
      "433c3aa5f08d57b59703c9f7fbe270ea3984e3f7d14eb6b31927df92cbaad840",
);
