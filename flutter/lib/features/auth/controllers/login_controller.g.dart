// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Submit state of the login form. `AsyncData` = idle/done,
/// `AsyncLoading` = submitting, `AsyncError(ApiException)` = failed.

@ProviderFor(LoginController)
final loginControllerProvider = LoginControllerProvider._();

/// Submit state of the login form. `AsyncData` = idle/done,
/// `AsyncLoading` = submitting, `AsyncError(ApiException)` = failed.
final class LoginControllerProvider
    extends $AsyncNotifierProvider<LoginController, void> {
  /// Submit state of the login form. `AsyncData` = idle/done,
  /// `AsyncLoading` = submitting, `AsyncError(ApiException)` = failed.
  LoginControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loginControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loginControllerHash();

  @$internal
  @override
  LoginController create() => LoginController();
}

String _$loginControllerHash() => r'c6b29eaacf916de97e3143fc6a2e58d5e82fd29b';

/// Submit state of the login form. `AsyncData` = idle/done,
/// `AsyncLoading` = submitting, `AsyncError(ApiException)` = failed.

abstract class _$LoginController extends $AsyncNotifier<void> {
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
