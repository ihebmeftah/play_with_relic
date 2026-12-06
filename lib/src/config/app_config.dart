import 'dart:io';

import 'package:dotenv/dotenv.dart';

/// Application configuration.
///
/// Values come from (highest priority first):
///   1. real process environment variables (`PORT=9000 dart run ...`)
///   2. the `.env` file in the working directory
///   3. the defaults below
class AppConfig {
  const AppConfig({
    this.host = '127.0.0.1',
    this.port = 8080,
    this.apiKey = 'dev-secret',
    this.corsOrigin = '*',
    this.logRequests = true,
    this.database = const DatabaseConfig(),
  });

  /// Loads config from [envFile] (default `.env`) merged with the process
  /// environment. A missing `.env` file is fine — defaults are used.
  factory AppConfig.load({String envFile = '.env'}) {
    final dotEnv = DotEnv(quiet: true)..load([envFile]);
    String? lookup(String key) => Platform.environment[key] ?? dotEnv[key];
    return AppConfig._fromLookup(lookup);
  }

  /// Builds config from an explicit map (handy in tests).
  factory AppConfig.fromMap(Map<String, String> env) =>
      AppConfig._fromLookup((key) => env[key]);

  factory AppConfig._fromLookup(String? Function(String key) env) {
    const d = AppConfig();
    const db = DatabaseConfig();
    return AppConfig(
      host: env('HOST') ?? d.host,
      port: _parseInt('PORT', env('PORT')) ?? d.port,
      apiKey: env('API_KEY') ?? d.apiKey,
      corsOrigin: env('CORS_ORIGIN') ?? d.corsOrigin,
      logRequests:
          _parseBool('LOG_REQUESTS', env('LOG_REQUESTS')) ?? d.logRequests,
      database: DatabaseConfig(
        host: env('DB_HOST') ?? db.host,
        port: _parseInt('DB_PORT', env('DB_PORT')) ?? db.port,
        name: env('DB_NAME') ?? db.name,
        testName: env('DB_TEST_NAME') ?? db.testName,
        user: env('DB_USER') ?? db.user,
        password: env('DB_PASSWORD') ?? db.password,
        ssl: _parseBool('DB_SSL', env('DB_SSL')) ?? db.ssl,
        logStatements:
            _parseBool('DB_LOG_SQL', env('DB_LOG_SQL')) ?? db.logStatements,
      ),
    );
  }

  final String host;
  final int port;

  /// Key expected in the `x-api-key` header for protected (write) routes.
  final String apiKey;
  final String corsOrigin;
  final bool logRequests;
  final DatabaseConfig database;

  static int? _parseInt(String key, String? value) {
    if (value == null || value.isEmpty) return null;
    return int.tryParse(value) ??
        (throw FormatException('$key must be an integer, got "$value"'));
  }

  static bool? _parseBool(String key, String? value) {
    if (value == null || value.isEmpty) return null;
    return switch (value.toLowerCase()) {
      'true' || '1' || 'yes' => true,
      'false' || '0' || 'no' => false,
      _ => throw FormatException('$key must be true/false, got "$value"'),
    };
  }
}

/// PostgreSQL connection settings (`DB_*` env vars).
class DatabaseConfig {
  const DatabaseConfig({
    this.host = 'localhost',
    this.port = 5432,
    this.name = 'relic_app',
    this.testName = 'relic_app_test',
    this.user = 'relic',
    this.password = 'relic',
    this.ssl = false,
    this.logStatements = false,
  });

  final String host;
  final int port;
  final String name;

  /// Database used by integration tests (created by the docker init script).
  final String testName;
  final String user;
  final String password;
  final bool ssl;

  /// Log every SQL statement the ORM sends.
  final bool logStatements;

  /// Same server/credentials, pointed at the test database.
  DatabaseConfig forTests() => DatabaseConfig(
    host: host,
    port: port,
    name: testName,
    testName: testName,
    user: user,
    password: password,
    ssl: ssl,
    logStatements: logStatements,
  );
}
