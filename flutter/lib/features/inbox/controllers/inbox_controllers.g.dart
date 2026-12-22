// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(inboxRepository)
final inboxRepositoryProvider = InboxRepositoryProvider._();

final class InboxRepositoryProvider
    extends
        $FunctionalProvider<InboxRepository, InboxRepository, InboxRepository>
    with $Provider<InboxRepository> {
  InboxRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxRepositoryHash();

  @$internal
  @override
  $ProviderElement<InboxRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InboxRepository create(Ref ref) {
    return inboxRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InboxRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InboxRepository>(value),
    );
  }
}

String _$inboxRepositoryHash() => r'9945acf70eff7729d383680084e567a8daa79b3b';

@ProviderFor(inboxSocket)
final inboxSocketProvider = InboxSocketProvider._();

final class InboxSocketProvider
    extends $FunctionalProvider<InboxSocket, InboxSocket, InboxSocket>
    with $Provider<InboxSocket> {
  InboxSocketProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxSocketProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxSocketHash();

  @$internal
  @override
  $ProviderElement<InboxSocket> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InboxSocket create(Ref ref) {
    return inboxSocket(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InboxSocket value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InboxSocket>(value),
    );
  }
}

String _$inboxSocketHash() => r'a094a31b3d66c744ae881d2f6b960d582d20f1b2';

/// The signed-in account, or `null` when signed out.

@ProviderFor(inboxMe)
final inboxMeProvider = InboxMeProvider._();

/// The signed-in account, or `null` when signed out.

final class InboxMeProvider
    extends $FunctionalProvider<AccountRef?, AccountRef?, AccountRef?>
    with $Provider<AccountRef?> {
  /// The signed-in account, or `null` when signed out.
  InboxMeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxMeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxMeHash();

  @$internal
  @override
  $ProviderElement<AccountRef?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountRef? create(Ref ref) {
    return inboxMe(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountRef? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountRef?>(value),
    );
  }
}

String _$inboxMeHash() => r'ef5a36a95f449cf5fb08c940b2a24d8f03c2a82e';

/// Whether the signed-in account may use the inbox (`inbox` permission).
/// Without it the inbox REST calls answer 403, so nothing is loaded.

@ProviderFor(inboxEnabled)
final inboxEnabledProvider = InboxEnabledProvider._();

/// Whether the signed-in account may use the inbox (`inbox` permission).
/// Without it the inbox REST calls answer 403, so nothing is loaded.

final class InboxEnabledProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the signed-in account may use the inbox (`inbox` permission).
  /// Without it the inbox REST calls answer 403, so nothing is loaded.
  InboxEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return inboxEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$inboxEnabledHash() => r'c279b1d2a99e1ff4b22ffdfe72ca1283b2d81672';

/// Keeps the realtime socket open while someone is signed in (and closes
/// it on sign-out or account switch). State = connection status.

@ProviderFor(InboxConnection)
final inboxConnectionProvider = InboxConnectionProvider._();

/// Keeps the realtime socket open while someone is signed in (and closes
/// it on sign-out or account switch). State = connection status.
final class InboxConnectionProvider
    extends $NotifierProvider<InboxConnection, InboxSocketStatus> {
  /// Keeps the realtime socket open while someone is signed in (and closes
  /// it on sign-out or account switch). State = connection status.
  InboxConnectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxConnectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxConnectionHash();

  @$internal
  @override
  InboxConnection create() => InboxConnection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InboxSocketStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InboxSocketStatus>(value),
    );
  }
}

String _$inboxConnectionHash() => r'd85aedbb318200e795ad76a8b37b6b3734da583b';

/// Keeps the realtime socket open while someone is signed in (and closes
/// it on sign-out or account switch). State = connection status.

abstract class _$InboxConnection extends $Notifier<InboxSocketStatus> {
  InboxSocketStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InboxSocketStatus, InboxSocketStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InboxSocketStatus, InboxSocketStatus>,
              InboxSocketStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Live presence changes since the lists were loaded, keyed by account.
/// Views combine it with the loaded value via [presenceOf].

@ProviderFor(InboxPresence)
final inboxPresenceProvider = InboxPresenceProvider._();

/// Live presence changes since the lists were loaded, keyed by account.
/// Views combine it with the loaded value via [presenceOf].
final class InboxPresenceProvider
    extends $NotifierProvider<InboxPresence, Map<AccountRef, Presence>> {
  /// Live presence changes since the lists were loaded, keyed by account.
  /// Views combine it with the loaded value via [presenceOf].
  InboxPresenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxPresenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxPresenceHash();

  @$internal
  @override
  InboxPresence create() => InboxPresence();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<AccountRef, Presence> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<AccountRef, Presence>>(value),
    );
  }
}

String _$inboxPresenceHash() => r'60967ff9ccd6846beea76a608d39f114a574d817';

/// Live presence changes since the lists were loaded, keyed by account.
/// Views combine it with the loaded value via [presenceOf].

abstract class _$InboxPresence extends $Notifier<Map<AccountRef, Presence>> {
  Map<AccountRef, Presence> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Map<AccountRef, Presence>, Map<AccountRef, Presence>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<AccountRef, Presence>, Map<AccountRef, Presence>>,
              Map<AccountRef, Presence>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Unseen messages for the signed-in account (sidebar badge), kept live by
/// socket events.

@ProviderFor(InboxUnread)
final inboxUnreadProvider = InboxUnreadProvider._();

/// Unseen messages for the signed-in account (sidebar badge), kept live by
/// socket events.
final class InboxUnreadProvider
    extends $AsyncNotifierProvider<InboxUnread, int> {
  /// Unseen messages for the signed-in account (sidebar badge), kept live by
  /// socket events.
  InboxUnreadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxUnreadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxUnreadHash();

  @$internal
  @override
  InboxUnread create() => InboxUnread();
}

String _$inboxUnreadHash() => r'30003e9ba6afa609ff936b064ebca7ddeac453a7';

/// Unseen messages for the signed-in account (sidebar badge), kept live by
/// socket events.

abstract class _$InboxUnread extends $AsyncNotifier<int> {
  FutureOr<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int>, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int>, int>,
              AsyncValue<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The inbox list: every contact, most recent conversation first, kept
/// live by socket events.

@ProviderFor(InboxConversations)
final inboxConversationsProvider = InboxConversationsProvider._();

/// The inbox list: every contact, most recent conversation first, kept
/// live by socket events.
final class InboxConversationsProvider
    extends $AsyncNotifierProvider<InboxConversations, List<Conversation>> {
  /// The inbox list: every contact, most recent conversation first, kept
  /// live by socket events.
  InboxConversationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxConversationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxConversationsHash();

  @$internal
  @override
  InboxConversations create() => InboxConversations();
}

String _$inboxConversationsHash() =>
    r'e5b79ba52f26f675d6c6704ae4881a3456ddb690';

/// The inbox list: every contact, most recent conversation first, kept
/// live by socket events.

abstract class _$InboxConversations extends $AsyncNotifier<List<Conversation>> {
  FutureOr<List<Conversation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Conversation>>, List<Conversation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Conversation>>, List<Conversation>>,
              AsyncValue<List<Conversation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The conversation with [contact] while it is on screen. Marks the
/// contact's messages as seen when it opens and as new ones arrive.

@ProviderFor(InboxThread)
final inboxThreadProvider = InboxThreadFamily._();

/// The conversation with [contact] while it is on screen. Marks the
/// contact's messages as seen when it opens and as new ones arrive.
final class InboxThreadProvider
    extends $AsyncNotifierProvider<InboxThread, ThreadState> {
  /// The conversation with [contact] while it is on screen. Marks the
  /// contact's messages as seen when it opens and as new ones arrive.
  InboxThreadProvider._({
    required InboxThreadFamily super.from,
    required AccountRef super.argument,
  }) : super(
         retry: null,
         name: r'inboxThreadProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$inboxThreadHash();

  @override
  String toString() {
    return r'inboxThreadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  InboxThread create() => InboxThread();

  @override
  bool operator ==(Object other) {
    return other is InboxThreadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$inboxThreadHash() => r'89c0e0d2dcc7636c5cd30de7be9eeee4f9f3a275';

/// The conversation with [contact] while it is on screen. Marks the
/// contact's messages as seen when it opens and as new ones arrive.

final class InboxThreadFamily extends $Family
    with
        $ClassFamilyOverride<
          InboxThread,
          AsyncValue<ThreadState>,
          ThreadState,
          FutureOr<ThreadState>,
          AccountRef
        > {
  InboxThreadFamily._()
    : super(
        retry: null,
        name: r'inboxThreadProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The conversation with [contact] while it is on screen. Marks the
  /// contact's messages as seen when it opens and as new ones arrive.

  InboxThreadProvider call(AccountRef contact) =>
      InboxThreadProvider._(argument: contact, from: this);

  @override
  String toString() => r'inboxThreadProvider';
}

/// The conversation with [contact] while it is on screen. Marks the
/// contact's messages as seen when it opens and as new ones arrive.

abstract class _$InboxThread extends $AsyncNotifier<ThreadState> {
  late final _$args = ref.$arg as AccountRef;
  AccountRef get contact => _$args;

  FutureOr<ThreadState> build(AccountRef contact);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ThreadState>, ThreadState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ThreadState>, ThreadState>,
              AsyncValue<ThreadState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
