// Migration draft: review every SQL statement before committing this file.
// After application, preserve this history and add a new migration for changes.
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
    ]),
  ],
);

final migration = Migration(
  version: 1,
  name: "initial",
  engine: Engine.postgresql,
  steps: [
    "CREATE TABLE \"users\" (\"id\" BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL, \"name\" TEXT NOT NULL, \"email\" TEXT NOT NULL UNIQUE, \"created_at\" TIMESTAMPTZ NOT NULL, \"updated_at\" TIMESTAMPTZ)",
  ],
  snapshot: frozenSchema,
  reviewedFingerprint:
      "558cd54b6e39132f8897b812aabbab08e9ca4dc825227100b6feacc98e3af2e9",
);
