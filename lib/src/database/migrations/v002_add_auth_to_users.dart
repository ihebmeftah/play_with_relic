// Reviewed history: do not edit after application. Add a new migration instead.
// Hand-written: the ORM cannot draft a NOT NULL column for a table that may
// already contain rows.
//
// Existing users get the placeholder hash '!', which never matches any
// password: they cannot log in until an admin sets a new password.
import 'package:orm/database.dart';
import 'package:orm/migration.dart';
import 'package:orm/schema.dart';

const frozenSchema = SchemaSnapshot(
  engine: Engine.postgresql,
  tables: [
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
        name: "role",
        field: "role",
        type: ScalarType.text,
        nullable: false,
        primaryKey: false,
        identity: false,
        unique: false,
        defaultValue: "user",
      ),
    ]),
  ],
);

const migrationSteps = [
  "ALTER TABLE \"users\" ADD COLUMN \"password_hash\" TEXT",
  "UPDATE \"users\" SET \"password_hash\" = '!' WHERE \"password_hash\" IS NULL",
  "ALTER TABLE \"users\" ALTER COLUMN \"password_hash\" SET NOT NULL",
  "ALTER TABLE \"users\" ADD COLUMN \"role\" TEXT NOT NULL DEFAULT 'user'",
];

final migration = Migration(
  version: 2,
  name: "add_auth_to_users",
  engine: Engine.postgresql,
  steps: migrationSteps,
  snapshot: frozenSchema,
  reviewedFingerprint:
      "8d947a493bfb3e0c29304f7a5c4e73a8a4f5af02789e0ca8d33ad1f1b0deb2a3",
);
