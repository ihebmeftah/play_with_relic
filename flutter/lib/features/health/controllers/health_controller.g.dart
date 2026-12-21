// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(healthRepository)
final healthRepositoryProvider = HealthRepositoryProvider._();

final class HealthRepositoryProvider
    extends
        $FunctionalProvider<
          HealthRepository,
          HealthRepository,
          HealthRepository
        >
    with $Provider<HealthRepository> {
  HealthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthRepositoryHash();

  @$internal
  @override
  $ProviderElement<HealthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HealthRepository create(Ref ref) {
    return healthRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HealthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HealthRepository>(value),
    );
  }
}

String _$healthRepositoryHash() => r'6c015f1b20a94cb5953dfe4e8b6fda6eede40662';

/// Server health. Built once when the app first opens (see `App`), kept
/// alive, and re-checked on demand with [recheck].

@ProviderFor(HealthController)
final healthControllerProvider = HealthControllerProvider._();

/// Server health. Built once when the app first opens (see `App`), kept
/// alive, and re-checked on demand with [recheck].
final class HealthControllerProvider
    extends $AsyncNotifierProvider<HealthController, HealthStatus> {
  /// Server health. Built once when the app first opens (see `App`), kept
  /// alive, and re-checked on demand with [recheck].
  HealthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthControllerHash();

  @$internal
  @override
  HealthController create() => HealthController();
}

String _$healthControllerHash() => r'51961b744f9568b1b83e9bb083558a04fe2d15a7';

/// Server health. Built once when the app first opens (see `App`), kept
/// alive, and re-checked on demand with [recheck].

abstract class _$HealthController extends $AsyncNotifier<HealthStatus> {
  FutureOr<HealthStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<HealthStatus>, HealthStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HealthStatus>, HealthStatus>,
              AsyncValue<HealthStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
