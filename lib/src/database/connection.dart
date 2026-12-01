import 'package:drift_postgres/drift_postgres.dart';
import 'package:postgres/postgres.dart';

import '../config/app_config.dart';
import 'app_database.dart';

/// Opens [AppDatabase] on PostgreSQL. The connection is lazy: it is
/// established (and migrations run) on the first query.
AppDatabase openDatabase(DatabaseConfig config) => AppDatabase(
  PgDatabase(
    endpoint: Endpoint(
      host: config.host,
      port: config.port,
      database: config.name,
      username: config.user,
      password: config.password,
    ),
    settings: ConnectionSettings(
      sslMode: config.ssl ? SslMode.require : SslMode.disable,
    ),
    logStatements: config.logStatements,
  ),
);
