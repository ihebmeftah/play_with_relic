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
    this.corsOrigin = '*',
    this.logRequests = true,
    this.trustProxy = false,
    this.uploadsDir = 'storage/uploads',
    this.geoIpLookup = true,
    this.database = const DatabaseConfig(),
    this.auth = const AuthConfig(),
    this.redis = const RedisConfig(),
    this.rateLimit = true,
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
    const a = AuthConfig();
    const r = RedisConfig();
    return AppConfig(
      host: env('HOST') ?? d.host,
      port: _parseInt('PORT', env('PORT')) ?? d.port,
      corsOrigin: env('CORS_ORIGIN') ?? d.corsOrigin,
      logRequests:
          _parseBool('LOG_REQUESTS', env('LOG_REQUESTS')) ?? d.logRequests,
      trustProxy: _parseBool('TRUST_PROXY', env('TRUST_PROXY')) ?? d.trustProxy,
      uploadsDir: _nonEmpty(env('UPLOADS_DIR')) ?? d.uploadsDir,
      geoIpLookup:
          _parseBool('GEOIP_LOOKUP', env('GEOIP_LOOKUP')) ?? d.geoIpLookup,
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
      auth: AuthConfig(
        jwtSecret: _parseSecret(env('JWT_SECRET')) ?? a.jwtSecret,
        tokenTtl: switch (_parseInt(
          'JWT_TTL_MINUTES',
          env('JWT_TTL_MINUTES'),
        )) {
          final minutes? => Duration(minutes: minutes),
          null => a.tokenTtl,
        },
        refreshTtl: switch (_parseInt(
          'REFRESH_TTL_DAYS',
          env('REFRESH_TTL_DAYS'),
        )) {
          final days? => Duration(days: days),
          null => a.refreshTtl,
        },
        bcryptCost:
            _parseInt('BCRYPT_COST', env('BCRYPT_COST')) ?? a.bcryptCost,
        adminEmail: _nonEmpty(env('ADMIN_EMAIL')),
        adminPassword: _nonEmpty(env('ADMIN_PASSWORD')),
        adminName: _nonEmpty(env('ADMIN_NAME')) ?? a.adminName,
      ),
      redis: RedisConfig(
        url: RedisConfig.parseUrl(_nonEmpty(env('REDIS_URL'))),
        keyPrefix: _nonEmpty(env('REDIS_PREFIX')) ?? r.keyPrefix,
        testDb: _parseInt('REDIS_TEST_DB', env('REDIS_TEST_DB')) ?? r.testDb,
      ),
      rateLimit: _parseBool('RATE_LIMIT', env('RATE_LIMIT')) ?? d.rateLimit,
    );
  }

  final String host;
  final int port;

  final String corsOrigin;
  final bool logRequests;

  /// Read the client IP from `X-Forwarded-For` (only behind a reverse proxy
  /// that sets it; otherwise clients could fake their IP).
  final bool trustProxy;

  /// Where uploaded files (profile photos, attachments) are written.
  final String uploadsDir;

  /// Resolve session IPs to a city/country with ip-api.com (sends the IP to
  /// that service). Private IPs are always "Local network".
  final bool geoIpLookup;
  final DatabaseConfig database;
  final AuthConfig auth;

  /// Redis (cache, rate limits, realtime between servers). Without a URL
  /// everything stays in this process's memory.
  final RedisConfig redis;

  /// Limit sign-in attempts (per IP, and failed logins per email).
  final bool rateLimit;

  static String? _nonEmpty(String? v) => (v == null || v.isEmpty) ? null : v;

  static String? _parseSecret(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length < 32) {
      throw const FormatException('JWT_SECRET must be at least 32 characters');
    }
    return value;
  }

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

/// Authentication settings (`JWT_*`, `BCRYPT_COST`, `ADMIN_*` env vars).
class AuthConfig {
  const AuthConfig({
    this.jwtSecret = 'dev-only-jwt-secret-change-me-0123456789',
    this.tokenTtl = const Duration(minutes: 60),
    this.refreshTtl = const Duration(days: 30),
    this.bcryptCost = 10,
    this.adminEmail,
    this.adminPassword,
    this.adminName = 'Admin',
  });

  /// HMAC key used to sign access tokens (HS256). At least 32 characters.
  final String jwtSecret;

  /// How long an access token stays valid.
  final Duration tokenTtl;

  /// How long a refresh token stays valid (each refresh issues a new one).
  final Duration refreshTtl;

  /// bcrypt work factor (4–31). Each +1 doubles the hashing time.
  final int bcryptCost;

  /// First admin, created at startup if no admin exists yet. Both required.
  final String? adminEmail;
  final String? adminPassword;
  final String adminName;
}

/// Redis settings (`REDIS_*` env vars). [url] `null` = no Redis: caches,
/// rate limits and realtime fan-out stay in memory (one server only).
class RedisConfig {
  const RedisConfig({this.url, this.keyPrefix = 'pwr', this.testDb = 15});

  /// `redis://[[user]:password@]host[:port][/db]`, parsed.
  final RedisUrl? url;

  /// Prepended to every key and channel (`pwr:`), so several apps can
  /// share one Redis.
  final String keyPrefix;

  /// Database index used by integration tests (flushed by them).
  final int testDb;

  bool get enabled => url != null;

  /// Same server, pointed at [testDb].
  RedisConfig forTests() => RedisConfig(
    url: url?.withDb(testDb),
    keyPrefix: keyPrefix,
    testDb: testDb,
  );

  static RedisUrl? parseUrl(String? value) {
    if (value == null) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'redis' && uri.scheme != 'rediss') ||
        uri.host.isEmpty) {
      throw FormatException(
        'REDIS_URL must look like redis://host:6379/0, got "$value"',
      );
    }
    final (user, password) = switch (uri.userInfo.split(':')) {
      [''] => (null, null),
      [final p] => (null, Uri.decodeComponent(p)),
      [final u, ...final rest] => (
        u.isEmpty ? null : Uri.decodeComponent(u),
        Uri.decodeComponent(rest.join(':')),
      ),
      _ => (null, null),
    };
    final path = uri.path.replaceAll('/', '');
    return RedisUrl(
      host: uri.host,
      port: uri.hasPort ? uri.port : 6379,
      db: path.isEmpty
          ? 0
          : int.tryParse(path) ??
                (throw FormatException('REDIS_URL database must be a number')),
      username: user,
      password: password,
      secure: uri.scheme == 'rediss',
    );
  }
}

/// A parsed `REDIS_URL`.
class RedisUrl {
  const RedisUrl({
    required this.host,
    this.port = 6379,
    this.db = 0,
    this.username,
    this.password,
    this.secure = false,
  });

  final String host;
  final int port;
  final int db;
  final String? username;
  final String? password;
  final bool secure;

  RedisUrl withDb(int db) => RedisUrl(
    host: host,
    port: port,
    db: db,
    username: username,
    password: password,
    secure: secure,
  );

  @override
  String toString() => '${secure ? 'rediss' : 'redis'}://$host:$port/$db';
}
