import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:logger/logger.dart';

import '../core/feedback/app_toaster.dart';
import 'app.dart';
import 'di/injection.dart';

/// Starts the app: clean URLs, DI, global error reporting, ProviderScope.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // /login instead of /#/login
  await configureDependencies();

  final log = getIt<Logger>();
  final toaster = getIt<AppToaster>();

  // Unexpected errors are logged and surfaced as a toast. The app keeps
  // running; nothing blocks the user.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    log.e('Flutter error', error: details.exception, stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.e('Uncaught error', error: error, stackTrace: stack);
    toaster.error(
      'Unexpected error',
      description: kReleaseMode
          ? 'Something went wrong. Please try again.'
          : '$error',
    );
    return true;
  };

  runApp(
    const ProviderScope(
      // Riverpod 3 retries failed providers by default. Errors are shown
      // with an explicit "Retry" instead, so don't hammer the API.
      retry: _noRetry,
      child: App(),
    ),
  );
}

Duration? _noRetry(int retryCount, Object error) => null;
