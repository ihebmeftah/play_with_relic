// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'990b4f2b809192e073db3dc8a867d859b111321a';

/// The signed-in user: `AsyncData(null)` = signed out,
/// `AsyncData(user)` = signed in, `AsyncLoading` = restoring on startup,
/// `AsyncError` = couldn't restore (e.g. offline).
///
/// The router redirects from this state, so screens never navigate on
/// sign-in/out themselves.

@ProviderFor(SessionController)
final sessionControllerProvider = SessionControllerProvider._();

/// The signed-in user: `AsyncData(null)` = signed out,
/// `AsyncData(user)` = signed in, `AsyncLoading` = restoring on startup,
/// `AsyncError` = couldn't restore (e.g. offline).
///
/// The router redirects from this state, so screens never navigate on
/// sign-in/out themselves.
final class SessionControllerProvider
    extends $AsyncNotifierProvider<SessionController, User?> {
  /// The signed-in user: `AsyncData(null)` = signed out,
  /// `AsyncData(user)` = signed in, `AsyncLoading` = restoring on startup,
  /// `AsyncError` = couldn't restore (e.g. offline).
  ///
  /// The router redirects from this state, so screens never navigate on
  /// sign-in/out themselves.
  SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  SessionController create() => SessionController();
}

String _$sessionControllerHash() => r'79313229a5d1231d143548c4ede8f23d81b7bb9b';

/// The signed-in user: `AsyncData(null)` = signed out,
/// `AsyncData(user)` = signed in, `AsyncLoading` = restoring on startup,
/// `AsyncError` = couldn't restore (e.g. offline).
///
/// The router redirects from this state, so screens never navigate on
/// sign-in/out themselves.

abstract class _$SessionController extends $AsyncNotifier<User?> {
  FutureOr<User?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<User?>, User?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<User?>, User?>,
              AsyncValue<User?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
