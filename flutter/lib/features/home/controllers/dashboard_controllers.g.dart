// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dashboardRepository)
final dashboardRepositoryProvider = DashboardRepositoryProvider._();

final class DashboardRepositoryProvider
    extends
        $FunctionalProvider<
          DashboardRepository,
          DashboardRepository,
          DashboardRepository
        >
    with $Provider<DashboardRepository> {
  DashboardRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardRepositoryHash();

  @$internal
  @override
  $ProviderElement<DashboardRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DashboardRepository create(Ref ref) {
    return dashboardRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DashboardRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DashboardRepository>(value),
    );
  }
}

String _$dashboardRepositoryHash() =>
    r'c729569633960b9a3a4df6c6e9fa611805a9e665';

/// The dashboard overview. Refetches when the account's permissions change
/// and every [dashboardRefreshInterval] while the dashboard is open (other
/// people move tasks too); `ref.invalidate(dashboardProvider)` after a
/// change made from the dashboard.

@ProviderFor(dashboard)
final dashboardProvider = DashboardProvider._();

/// The dashboard overview. Refetches when the account's permissions change
/// and every [dashboardRefreshInterval] while the dashboard is open (other
/// people move tasks too); `ref.invalidate(dashboardProvider)` after a
/// change made from the dashboard.

final class DashboardProvider
    extends
        $FunctionalProvider<
          AsyncValue<Dashboard>,
          Dashboard,
          FutureOr<Dashboard>
        >
    with $FutureModifier<Dashboard>, $FutureProvider<Dashboard> {
  /// The dashboard overview. Refetches when the account's permissions change
  /// and every [dashboardRefreshInterval] while the dashboard is open (other
  /// people move tasks too); `ref.invalidate(dashboardProvider)` after a
  /// change made from the dashboard.
  DashboardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardHash();

  @$internal
  @override
  $FutureProviderElement<Dashboard> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Dashboard> create(Ref ref) {
    return dashboard(ref);
  }
}

String _$dashboardHash() => r'deada86ece90ed7759f49f31bb8831b5d4e51ad5';
