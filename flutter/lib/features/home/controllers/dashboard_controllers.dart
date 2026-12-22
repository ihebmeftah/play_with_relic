import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../auth/controllers/session_controller.dart';
import '../data/dashboard_repository.dart';
import '../models/dashboard.dart';

part 'dashboard_controllers.g.dart';

@Riverpod(keepAlive: true)
DashboardRepository dashboardRepository(Ref ref) =>
    getIt<DashboardRepository>();

/// The dashboard overview. Refetches when the account's permissions change
/// and every [dashboardRefreshInterval] while the dashboard is open (other
/// people move tasks too); `ref.invalidate(dashboardProvider)` after a
/// change made from the dashboard.
@riverpod
Future<Dashboard> dashboard(Ref ref) {
  ref.watch(accessProvider);
  final timer = Timer(dashboardRefreshInterval, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(dashboardRepositoryProvider).load();
}

const dashboardRefreshInterval = Duration(minutes: 1);
