// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'core_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Riverpod views of get_it singletons. Override these in tests.

@ProviderFor(appEnv)
final appEnvProvider = AppEnvProvider._();

/// Riverpod views of get_it singletons. Override these in tests.

final class AppEnvProvider extends $FunctionalProvider<AppEnv, AppEnv, AppEnv>
    with $Provider<AppEnv> {
  /// Riverpod views of get_it singletons. Override these in tests.
  AppEnvProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appEnvProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appEnvHash();

  @$internal
  @override
  $ProviderElement<AppEnv> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppEnv create(Ref ref) {
    return appEnv(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppEnv value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppEnv>(value),
    );
  }
}

String _$appEnvHash() => r'9465a6d0d1a9d66c0ac017956d8d4df6636d2699';

@ProviderFor(toaster)
final toasterProvider = ToasterProvider._();

final class ToasterProvider
    extends $FunctionalProvider<AppToaster, AppToaster, AppToaster>
    with $Provider<AppToaster> {
  ToasterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'toasterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toasterHash();

  @$internal
  @override
  $ProviderElement<AppToaster> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppToaster create(Ref ref) {
    return toaster(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppToaster value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppToaster>(value),
    );
  }
}

String _$toasterHash() => r'5be6ed056ee62f086cfc58adb4f2feb9dcca4f68';

@ProviderFor(authEventBus)
final authEventBusProvider = AuthEventBusProvider._();

final class AuthEventBusProvider
    extends $FunctionalProvider<AuthEventBus, AuthEventBus, AuthEventBus>
    with $Provider<AuthEventBus> {
  AuthEventBusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authEventBusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authEventBusHash();

  @$internal
  @override
  $ProviderElement<AuthEventBus> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthEventBus create(Ref ref) {
    return authEventBus(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthEventBus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthEventBus>(value),
    );
  }
}

String _$authEventBusHash() => r'280986a6dd120333c03b978e259726a98966f436';
