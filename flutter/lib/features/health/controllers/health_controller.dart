import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../data/health_repository.dart';
import '../models/health_status.dart';

part 'health_controller.g.dart';

@Riverpod(keepAlive: true)
HealthRepository healthRepository(Ref ref) => getIt<HealthRepository>();

/// Server health. Built once when the app first opens (see `App`), kept
/// alive, and re-checked on demand with [recheck].
@Riverpod(keepAlive: true)
class HealthController extends _$HealthController {
  @override
  Future<HealthStatus> build() => ref.watch(healthRepositoryProvider).check();

  Future<void> recheck() async {
    state = const AsyncLoading<HealthStatus>();
    state = AsyncData(await ref.read(healthRepositoryProvider).check());
  }
}
