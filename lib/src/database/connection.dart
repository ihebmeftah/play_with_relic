import 'package:orm/migration.dart';
import 'package:orm/postgres.dart';

import '../config/app_config.dart';
import 'app_database.db.dart';
import 'migrations/history.dart' as migrations;

export 'app_database.db.dart' show AppDatabase, AppSession;

/// Opens the generated [AppDatabase] on PostgreSQL (`package:orm`).
///
/// The pool connects lazily on the first query. Call [migrateDatabase] once
/// at startup before serving traffic.
AppDatabase openDatabase(DatabaseConfig config) => AppDatabase(
  PostgresDriver(
    Endpoint(
      host: config.host,
      port: config.port,
      database: config.name,
      username: config.user,
      password: config.password,
    ),
    settings: PoolSettings(
      sslMode: config.ssl ? SslMode.require : SslMode.disable,
    ),
  ),
  onEvent: config.logStatements
      ? (e) => print('[sql] ${e.sql} (${e.elapsed.inMicroseconds}µs)')
      : null,
);

/// Applies pending migrations from `migrations/history.dart` (idempotent,
/// transactional, guarded by a Postgres advisory lock).
Future<void> migrateDatabase(AppDatabase db) =>
    MigrationRunner(db.database, migrations.history).apply();

extension AppDatabasePing on AppDatabase {
  /// Cheap connectivity check (used by /health and at startup).
  Future<bool> ping() async {
    try {
      await session.run('SELECT 1');
      return true;
    } catch (_) {
      return false;
    }
  }
}
