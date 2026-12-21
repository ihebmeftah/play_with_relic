// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_refresh_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Submit state of "refresh profile" (`GET /auth/me`) on the dashboard.

@ProviderFor(ProfileRefreshController)
final profileRefreshControllerProvider = ProfileRefreshControllerProvider._();

/// Submit state of "refresh profile" (`GET /auth/me`) on the dashboard.
final class ProfileRefreshControllerProvider
    extends $AsyncNotifierProvider<ProfileRefreshController, void> {
  /// Submit state of "refresh profile" (`GET /auth/me`) on the dashboard.
  ProfileRefreshControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRefreshControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRefreshControllerHash();

  @$internal
  @override
  ProfileRefreshController create() => ProfileRefreshController();
}

String _$profileRefreshControllerHash() =>
    r'30f7d6e30b0b7cc90cf968de6774a5f47ce9a315';

/// Submit state of "refresh profile" (`GET /auth/me`) on the dashboard.

abstract class _$ProfileRefreshController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
