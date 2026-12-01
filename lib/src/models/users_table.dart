import 'package:drift/drift.dart';
import 'package:drift_postgres/drift_postgres.dart';

/// `users` table (drift). Generated row class: [UserRow]; insert/update
/// helper: `UsersCompanion`. Map rows to the `User` entity in the repository.
///
/// Timestamps use native Postgres `timestamptz` ([PgTypes]) — drift's
/// built-in `dateTime()` + `currentDateAndTime` emit SQLite-only SQL.
@DataClassName('UserRow')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().withLength(max: 254).unique()();
  Column<PgDateTime> get createdAt =>
      customType(PgTypes.timestampWithTimezone).withDefault(now())();
  Column<PgDateTime> get updatedAt =>
      customType(PgTypes.timestampWithTimezone).nullable()();
}
