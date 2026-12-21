import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/config/app_env.dart';
import '../../core/feedback/app_toaster.dart';
import '../../core/network/auth_events.dart';
import 'injection.dart';

part 'core_providers.g.dart';

/// Riverpod views of get_it singletons. Override these in tests.

@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => getIt<AppEnv>();

@Riverpod(keepAlive: true)
AppToaster toaster(Ref ref) => getIt<AppToaster>();

@Riverpod(keepAlive: true)
AuthEventBus authEventBus(Ref ref) => getIt<AuthEventBus>();
