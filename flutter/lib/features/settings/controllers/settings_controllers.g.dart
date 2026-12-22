// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'06cf76cc1f329bde36309cde9d57bf1a06f28445';

@ProviderFor(imageFilePicker)
final imageFilePickerProvider = ImageFilePickerProvider._();

final class ImageFilePickerProvider
    extends
        $FunctionalProvider<ImageFilePicker, ImageFilePicker, ImageFilePicker>
    with $Provider<ImageFilePicker> {
  ImageFilePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imageFilePickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imageFilePickerHash();

  @$internal
  @override
  $ProviderElement<ImageFilePicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageFilePicker create(Ref ref) {
    return imageFilePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageFilePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageFilePicker>(value),
    );
  }
}

String _$imageFilePickerHash() => r'ce8dc140894a5089a5ef33dd8f9faa5c2422cf73';

/// Profile form (name, email). On success the signed-in user is replaced.

@ProviderFor(ProfileFormController)
final profileFormControllerProvider = ProfileFormControllerProvider._();

/// Profile form (name, email). On success the signed-in user is replaced.
final class ProfileFormControllerProvider
    extends $AsyncNotifierProvider<ProfileFormController, void> {
  /// Profile form (name, email). On success the signed-in user is replaced.
  ProfileFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileFormControllerHash();

  @$internal
  @override
  ProfileFormController create() => ProfileFormController();
}

String _$profileFormControllerHash() =>
    r'ad104dbd1de32fa62782952129a236ce74db724e';

/// Profile form (name, email). On success the signed-in user is replaced.

abstract class _$ProfileFormController extends $AsyncNotifier<void> {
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

/// Change-password form. The server signs out every other session, so
/// the sessions list is refreshed.

@ProviderFor(PasswordFormController)
final passwordFormControllerProvider = PasswordFormControllerProvider._();

/// Change-password form. The server signs out every other session, so
/// the sessions list is refreshed.
final class PasswordFormControllerProvider
    extends $AsyncNotifierProvider<PasswordFormController, void> {
  /// Change-password form. The server signs out every other session, so
  /// the sessions list is refreshed.
  PasswordFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'passwordFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$passwordFormControllerHash();

  @$internal
  @override
  PasswordFormController create() => PasswordFormController();
}

String _$passwordFormControllerHash() =>
    r'5800979be439f3d874e8cd216cd1b808e14dd646';

/// Change-password form. The server signs out every other session, so
/// the sessions list is refreshed.

abstract class _$PasswordFormController extends $AsyncNotifier<void> {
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

/// Profile photo: pick + upload, or remove. State = the running action
/// (`AsyncData(uploading)` while busy). Errors, including a file the API
/// would refuse (checked before uploading), become `AsyncError` for the
/// view to toast.

@ProviderFor(AvatarController)
final avatarControllerProvider = AvatarControllerProvider._();

/// Profile photo: pick + upload, or remove. State = the running action
/// (`AsyncData(uploading)` while busy). Errors, including a file the API
/// would refuse (checked before uploading), become `AsyncError` for the
/// view to toast.
final class AvatarControllerProvider
    extends $AsyncNotifierProvider<AvatarController, AvatarAction> {
  /// Profile photo: pick + upload, or remove. State = the running action
  /// (`AsyncData(uploading)` while busy). Errors, including a file the API
  /// would refuse (checked before uploading), become `AsyncError` for the
  /// view to toast.
  AvatarControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarControllerHash();

  @$internal
  @override
  AvatarController create() => AvatarController();
}

String _$avatarControllerHash() => r'ce5b86246866e63d62c490cd2ec845891c5ee3ee';

/// Profile photo: pick + upload, or remove. State = the running action
/// (`AsyncData(uploading)` while busy). Errors, including a file the API
/// would refuse (checked before uploading), become `AsyncError` for the
/// view to toast.

abstract class _$AvatarController extends $AsyncNotifier<AvatarAction> {
  FutureOr<AvatarAction> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AvatarAction>, AvatarAction>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AvatarAction>, AvatarAction>,
              AsyncValue<AvatarAction>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The signed-in account's sessions (current first). Refreshes itself when
/// the socket says the list changed (sign-in elsewhere, session ended).

@ProviderFor(Sessions)
final sessionsProvider = SessionsProvider._();

/// The signed-in account's sessions (current first). Refreshes itself when
/// the socket says the list changed (sign-in elsewhere, session ended).
final class SessionsProvider
    extends $AsyncNotifierProvider<Sessions, List<Session>> {
  /// The signed-in account's sessions (current first). Refreshes itself when
  /// the socket says the list changed (sign-in elsewhere, session ended).
  SessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionsHash();

  @$internal
  @override
  Sessions create() => Sessions();
}

String _$sessionsHash() => r'2f18de6bf59a39f255d99c2e35939796fad0d074';

/// The signed-in account's sessions (current first). Refreshes itself when
/// the socket says the list changed (sign-in elsewhere, session ended).

abstract class _$Sessions extends $AsyncNotifier<List<Session>> {
  FutureOr<List<Session>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Session>>, List<Session>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Session>>, List<Session>>,
              AsyncValue<List<Session>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Ends sessions from this device. Returns `null` on success, or the error
/// for the view to toast.

@ProviderFor(SessionRevokeController)
final sessionRevokeControllerProvider = SessionRevokeControllerProvider._();

/// Ends sessions from this device. Returns `null` on success, or the error
/// for the view to toast.
final class SessionRevokeControllerProvider
    extends $AsyncNotifierProvider<SessionRevokeController, void> {
  /// Ends sessions from this device. Returns `null` on success, or the error
  /// for the view to toast.
  SessionRevokeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionRevokeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionRevokeControllerHash();

  @$internal
  @override
  SessionRevokeController create() => SessionRevokeController();
}

String _$sessionRevokeControllerHash() =>
    r'23df4030b844a7d0c4f108bdc8931620e883a5f8';

/// Ends sessions from this device. Returns `null` on success, or the error
/// for the view to toast.

abstract class _$SessionRevokeController extends $AsyncNotifier<void> {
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
