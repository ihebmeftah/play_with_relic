import 'package:drift/drift.dart';
// Needed by the generated part for PgDateTime / PgTypes columns.
import 'package:drift_postgres/drift_postgres.dart';

import '../models/users_table.dart';

part 'app_database.g.dart';

/// The drift database. Register every table in [DriftDatabase.tables].
///
/// Schema changes: bump [schemaVersion] and add a step to `onUpgrade`.
@DriftDatabase(tables: [Users])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Example for schemaVersion 2:
      // if (from < 2) await m.addColumn(users, users.avatarUrl);
    },
  );

  /// Cheap connectivity check (used by /health and at startup).
  Future<bool> ping() async {
    try {
      await customSelect('SELECT 1').get();
      return true;
    } catch (_) {
      return false;
    }
  }
}
