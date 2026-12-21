/// Build-time configuration read from `.env` via
/// `--dart-define-from-file=.env` (see `Makefile`).
///
/// Everything here is compiled into the web bundle and is public. Never put
/// secrets in `.env`; per-user secrets go through `TokenStorage`.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment parse(String raw) => AppEnvironment.values.firstWhere(
    (e) => e.name == raw.trim().toLowerCase(),
    orElse: () => AppEnvironment.development,
  );
}

class AppEnv {
  const AppEnv({
    required this.appName,
    required this.environment,
    required this.apiBaseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
    required this.enableHttpLogs,
  });

  /// Reads the compile-time defines. Defaults keep `flutter run` working
  /// without a `.env` (pointing at the local Relic API).
  factory AppEnv.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8080',
    );
    return AppEnv(
      appName: const String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'Taskflow',
      ),
      environment: AppEnvironment.parse(
        const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
      ),
      apiBaseUrl: normalizeBaseUrl(baseUrl),
      connectTimeout: const Duration(
        milliseconds: int.fromEnvironment(
          'API_CONNECT_TIMEOUT_MS',
          defaultValue: 10000,
        ),
      ),
      receiveTimeout: const Duration(
        milliseconds: int.fromEnvironment(
          'API_RECEIVE_TIMEOUT_MS',
          defaultValue: 15000,
        ),
      ),
      enableHttpLogs: const bool.fromEnvironment(
        'ENABLE_HTTP_LOGS',
        defaultValue: true,
      ),
    );
  }

  final String appName;
  final AppEnvironment environment;
  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableHttpLogs;

  bool get isProduction => environment == AppEnvironment.production;

  /// Validates and strips a trailing slash so paths like `/health` join
  /// cleanly. Throws [FormatException] for anything but an absolute http(s)
  /// URL, so a broken `.env` fails at startup instead of on the first call.
  static String normalizeBaseUrl(String raw) {
    final value = raw.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      throw FormatException('API_BASE_URL must be an http(s) URL', raw);
    }
    return value;
  }
}
