// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachments_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(attachmentsRepository)
final attachmentsRepositoryProvider = AttachmentsRepositoryProvider._();

final class AttachmentsRepositoryProvider
    extends
        $FunctionalProvider<
          AttachmentsRepository,
          AttachmentsRepository,
          AttachmentsRepository
        >
    with $Provider<AttachmentsRepository> {
  AttachmentsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentsRepositoryHash();

  @$internal
  @override
  $ProviderElement<AttachmentsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AttachmentsRepository create(Ref ref) {
    return attachmentsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentsRepository>(value),
    );
  }
}

String _$attachmentsRepositoryHash() =>
    r'3ea2aaf43cc7fc889255658a165630726931214a';

@ProviderFor(attachmentPicker)
final attachmentPickerProvider = AttachmentPickerProvider._();

final class AttachmentPickerProvider
    extends
        $FunctionalProvider<
          AttachmentPicker,
          AttachmentPicker,
          AttachmentPicker
        >
    with $Provider<AttachmentPicker> {
  AttachmentPickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentPickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentPickerHash();

  @$internal
  @override
  $ProviderElement<AttachmentPicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AttachmentPicker create(Ref ref) {
    return attachmentPicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentPicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentPicker>(value),
    );
  }
}

String _$attachmentPickerHash() => r'c1de5ec0fb692e66ee3adfa6df1726a24fc51229';

@ProviderFor(voiceRecorder)
final voiceRecorderProvider = VoiceRecorderProvider._();

final class VoiceRecorderProvider
    extends $FunctionalProvider<VoiceRecorder, VoiceRecorder, VoiceRecorder>
    with $Provider<VoiceRecorder> {
  VoiceRecorderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceRecorderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceRecorderHash();

  @$internal
  @override
  $ProviderElement<VoiceRecorder> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoiceRecorder create(Ref ref) {
    return voiceRecorder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceRecorder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceRecorder>(value),
    );
  }
}

String _$voiceRecorderHash() => r'0fdaed2701b9c618a68ed489beedc5ce0de999f0';

@ProviderFor(clipPlayer)
final clipPlayerProvider = ClipPlayerProvider._();

final class ClipPlayerProvider
    extends $FunctionalProvider<ClipPlayer, ClipPlayer, ClipPlayer>
    with $Provider<ClipPlayer> {
  ClipPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clipPlayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clipPlayerHash();

  @$internal
  @override
  $ProviderElement<ClipPlayer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClipPlayer create(Ref ref) {
    return clipPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClipPlayer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClipPlayer>(value),
    );
  }
}

String _$clipPlayerHash() => r'e8ebee957038d66df15147c9a4c438a3d9951c0a';

@ProviderFor(fileSaver)
final fileSaverProvider = FileSaverProvider._();

final class FileSaverProvider
    extends $FunctionalProvider<FileSaver, FileSaver, FileSaver>
    with $Provider<FileSaver> {
  FileSaverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileSaverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileSaverHash();

  @$internal
  @override
  $ProviderElement<FileSaver> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileSaver create(Ref ref) {
    return fileSaver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileSaver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileSaver>(value),
    );
  }
}

String _$fileSaverHash() => r'b6368439605395246a46f6dc4d9bafb36b0d5a7c';

/// Plays voice clips, one at a time across the app. Stops when no clip is
/// on screen any more.

@ProviderFor(ClipPlayback)
final clipPlaybackProvider = ClipPlaybackProvider._();

/// Plays voice clips, one at a time across the app. Stops when no clip is
/// on screen any more.
final class ClipPlaybackProvider
    extends $NotifierProvider<ClipPlayback, ClipState> {
  /// Plays voice clips, one at a time across the app. Stops when no clip is
  /// on screen any more.
  ClipPlaybackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clipPlaybackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clipPlaybackHash();

  @$internal
  @override
  ClipPlayback create() => ClipPlayback();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClipState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClipState>(value),
    );
  }
}

String _$clipPlaybackHash() => r'33a41a27a873da804cc35e07f8c8dedcb48b1509';

/// Plays voice clips, one at a time across the app. Stops when no clip is
/// on screen any more.

abstract class _$ClipPlayback extends $Notifier<ClipState> {
  ClipState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ClipState, ClipState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClipState, ClipState>,
              ClipState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Downloads attachments to the user's device; state = ids in progress.

@ProviderFor(AttachmentDownloads)
final attachmentDownloadsProvider = AttachmentDownloadsProvider._();

/// Downloads attachments to the user's device; state = ids in progress.
final class AttachmentDownloadsProvider
    extends $NotifierProvider<AttachmentDownloads, Set<int>> {
  /// Downloads attachments to the user's device; state = ids in progress.
  AttachmentDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentDownloadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentDownloadsHash();

  @$internal
  @override
  AttachmentDownloads create() => AttachmentDownloads();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$attachmentDownloadsHash() =>
    r'66e75ed842e2368b3cac8629b2a48b382efafebb';

/// Downloads attachments to the user's device; state = ids in progress.

abstract class _$AttachmentDownloads extends $Notifier<Set<int>> {
  Set<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<int>, Set<int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<int>, Set<int>>,
              Set<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
