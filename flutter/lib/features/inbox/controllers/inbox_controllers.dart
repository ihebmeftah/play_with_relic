import 'dart:async';
import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/di/injection.dart';
import '../../attachments/controllers/attachments_controllers.dart';
import '../../attachments/models/attachment.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../data/inbox_repository.dart';
import '../data/inbox_socket.dart';
import '../models/inbox.dart';

part 'inbox_controllers.g.dart';

@Riverpod(keepAlive: true)
InboxRepository inboxRepository(Ref ref) => getIt<InboxRepository>();

@Riverpod(keepAlive: true)
InboxSocket inboxSocket(Ref ref) => getIt<InboxSocket>();

/// The signed-in account, or `null` when signed out.
@Riverpod(keepAlive: true)
AccountRef? inboxMe(Ref ref) {
  final user = ref.watch(sessionControllerProvider).value;
  return user == null ? null : AccountRef.of(user);
}

/// Whether the signed-in account may use the inbox (`inbox` permission).
/// Without it the inbox REST calls answer 403, so nothing is loaded.
@Riverpod(keepAlive: true)
bool inboxEnabled(Ref ref) =>
    ref.watch(sessionControllerProvider).value?.can(Permission.inbox) ?? false;

/// Keeps the realtime socket open while someone is signed in (and closes
/// it on sign-out or account switch). State = connection status.
@Riverpod(keepAlive: true)
class InboxConnection extends _$InboxConnection {
  @override
  InboxSocketStatus build() {
    final socket = ref.watch(inboxSocketProvider);
    final me = ref.watch(inboxMeProvider);
    if (me == null) return InboxSocketStatus.offline;
    socket.start();
    final sub = socket.statusChanges.listen((s) => state = s);
    final kicked = socket.events.listen((event) {
      switch (event) {
        case AccountDeactivated():
          unawaited(_signOutDeactivated());
        case SessionRevoked():
          unawaited(_signOutRevoked());
        case AccountChanged():
          unawaited(_reloadAccount());
        case SessionsChanged(
          reason: SessionsChangeReason.created,
          :final device,
          :final location,
        ):
          ref
              .read(toasterProvider)
              .info(
                'New sign-in',
                description: [
                  device ?? 'Unknown device',
                  ?location,
                ].join(' · '),
              );
        default:
      }
    });
    ref.onDispose(() {
      unawaited(sub.cancel());
      unawaited(kicked.cancel());
      unawaited(socket.stop());
    });
    return socket.status;
  }

  /// The admin changed this account (e.g. its permissions): reload it so
  /// the router, the sidebar and the pages follow. A failure is ignored
  /// (the next refresh or sign-in brings the change).
  Future<void> _reloadAccount() async {
    try {
      await ref.read(sessionControllerProvider.notifier).refreshProfile();
    } catch (_) {}
  }

  /// The admin deactivated this account: the server already revoked every
  /// token, so sign out locally (the router then shows the login page).
  Future<void> _signOutDeactivated() async {
    final toaster = ref.read(toasterProvider);
    await ref.read(sessionControllerProvider.notifier).signOut();
    toaster.error(
      'Your account has been deactivated',
      description: 'Contact your admin to get access again.',
    );
  }

  /// This session was ended from another device (Settings → Sessions):
  /// the server already revoked its tokens, so sign out locally.
  Future<void> _signOutRevoked() async {
    final toaster = ref.read(toasterProvider);
    await ref.read(sessionControllerProvider.notifier).signOut();
    toaster.warning(
      'You were signed out',
      description: 'This session was ended from another device.',
    );
  }
}

/// Live presence changes since the lists were loaded, keyed by account.
/// Views combine it with the loaded value via [presenceOf].
@Riverpod(keepAlive: true)
class InboxPresence extends _$InboxPresence {
  @override
  Map<AccountRef, Presence> build() {
    final me = ref.watch(inboxMeProvider);
    if (me == null) return const {};
    final socket = ref.watch(inboxSocketProvider);
    final sub = socket.events.listen((event) {
      if (event is PresenceUpdate) {
        state = {
          ...state,
          event.account: Presence(
            online: event.online,
            lastSeenAt: event.lastSeenAt ?? state[event.account]?.lastSeenAt,
          ),
        };
      }
    });
    // After a drop, an online flag may be stale: trust the refetched lists.
    _refetchOnReconnect(ref, () => state = const {});
    ref.onDispose(sub.cancel);
    return const {};
  }
}

/// [account]'s presence: the live value if one arrived, else the loaded one.
Presence presenceOf(
  Map<AccountRef, Presence> live,
  AccountRef account, {
  required bool online,
  DateTime? lastSeenAt,
}) => live[account] ?? Presence(online: online, lastSeenAt: lastSeenAt);

/// Calls [onReconnect] whenever the socket comes back live after a drop:
/// events sent meanwhile were missed, so state must be refetched.
void _refetchOnReconnect(Ref ref, void Function() onReconnect) {
  ref.listen(inboxConnectionProvider, (previous, next) {
    if (previous == InboxSocketStatus.connecting &&
        next == InboxSocketStatus.live) {
      onReconnect();
    }
  });
}

/// Unseen messages for the signed-in account (sidebar badge), kept live by
/// socket events.
@Riverpod(keepAlive: true)
class InboxUnread extends _$InboxUnread {
  @override
  Future<int> build() async {
    final me = ref.watch(inboxMeProvider);
    if (me == null || !ref.watch(inboxEnabledProvider)) return 0;
    _refetchOnReconnect(ref, ref.invalidateSelf);
    final sub = ref.watch(inboxSocketProvider).events.listen((event) {
      final count = state.value;
      if (count == null) return;
      switch (event) {
        case MessageReceived(:final message)
            when message.recipient == me && !message.seen:
          state = AsyncData(count + 1);
        case MessageDeleted(:final message)
            when message.recipient == me && !message.seen:
          state = AsyncData(math.max(0, count - 1));
        case MessagesSeen(:final reader, :final messageIds) when reader == me:
          state = AsyncData(math.max(0, count - messageIds.length));
        default:
      }
    });
    ref.onDispose(sub.cancel);
    return ref.read(inboxRepositoryProvider).unreadCount();
  }
}

/// The inbox list: every contact, most recent conversation first, kept
/// live by socket events.
@riverpod
class InboxConversations extends _$InboxConversations {
  @override
  Future<List<Conversation>> build() async {
    final me = ref.watch(inboxMeProvider);
    if (me == null || !ref.watch(inboxEnabledProvider)) return const [];
    _refetchOnReconnect(ref, ref.invalidateSelf);
    final sub = ref
        .watch(inboxSocketProvider)
        .events
        .listen((e) => _apply(me, e));
    ref.onDispose(sub.cancel);
    return ref.read(inboxRepositoryProvider).conversations();
  }

  void _apply(AccountRef me, InboxEvent event) {
    final rows = state.value;
    if (rows == null) return;
    switch (event) {
      case MessageReceived(:final message):
        final other = message.other(me);
        final i = rows.indexWhere((c) => c.contact.ref == other);
        if (i < 0) {
          ref.invalidateSelf(); // someone new joined the workspace
          return;
        }
        final row = rows[i];
        final incoming = message.sender == other && !message.seen;
        state = AsyncData([
          row.copyWith(
            lastMessage: message,
            unreadCount: row.unreadCount + (incoming ? 1 : 0),
          ),
          for (final (j, c) in rows.indexed)
            if (j != i) c,
        ]);
      case MessageDeleted(:final message):
        final other = message.other(me);
        final unseen = message.sender == other && !message.seen;
        state = AsyncData([
          for (final c in rows)
            if (c.contact.ref == other)
              c.copyWith(
                lastMessage: c.lastMessage?.id == message.id ? message : null,
                unreadCount: math.max(0, c.unreadCount - (unseen ? 1 : 0)),
              )
            else
              c,
        ]);
      case MessagesSeen(:final reader, :final sender, :final messageIds):
        state = AsyncData([
          for (final c in rows)
            if (reader == me && c.contact.ref == sender)
              Conversation(
                contact: c.contact,
                lastMessage: _seen(c.lastMessage, messageIds, event.readAt),
                unreadCount: math.max(0, c.unreadCount - messageIds.length),
              )
            else if (sender == me && c.contact.ref == reader)
              Conversation(
                contact: c.contact,
                lastMessage: _seen(c.lastMessage, messageIds, event.readAt),
                unreadCount: c.unreadCount,
              )
            else
              c,
        ]);
      case PresenceUpdate() ||
          AccountDeactivated() ||
          SessionsChanged() ||
          SessionRevoked() ||
          AccountChanged():
        break; // presence lives in InboxPresence
    }
  }

  static Message? _seen(Message? m, Set<int> ids, DateTime at) =>
      m != null && ids.contains(m.id) ? m.seenAt(at) : m;
}

/// An open conversation: oldest first, plus whether older pages exist.
class ThreadState {
  const ThreadState({
    required this.messages,
    required this.hasMore,
    this.loadingOlder = false,
  });

  final List<Message> messages;
  final bool hasMore;
  final bool loadingOlder;

  ThreadState copyWith({
    List<Message>? messages,
    bool? hasMore,
    bool? loadingOlder,
  }) => ThreadState(
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

/// The conversation with [contact] while it is on screen. Marks the
/// contact's messages as seen when it opens and as new ones arrive.
@riverpod
class InboxThread extends _$InboxThread {
  var _marking = false;
  var _markAgain = false;

  @override
  Future<ThreadState> build(AccountRef contact) async {
    final me = ref.watch(inboxMeProvider);
    if (me == null) throw StateError('Signed out');
    _refetchOnReconnect(ref, ref.invalidateSelf);
    final sub = ref
        .watch(inboxSocketProvider)
        .events
        .listen((e) => _apply(me, e));
    ref.onDispose(sub.cancel);

    final page = await ref.read(inboxRepositoryProvider).messages(contact);
    if (page.messages.any((m) => m.sender == contact && !m.seen)) {
      unawaited(_markRead());
    }
    return ThreadState(messages: page.messages, hasMore: page.hasMore);
  }

  void _apply(AccountRef me, InboxEvent event) {
    final thread = state.value;
    if (thread == null) return;
    switch (event) {
      case MessageReceived(:final message) when message.other(me) == contact:
        state = AsyncData(thread.copyWith(messages: _merge(thread, message)));
        if (message.sender == contact) unawaited(_markRead());
      case MessageDeleted(:final message) when message.other(me) == contact:
        state = AsyncData(thread.copyWith(messages: _replace(thread, message)));
      case MessagesSeen(:final reader, :final sender, :final messageIds)
          when {reader, sender}.containsAll({me, contact}):
        state = AsyncData(
          thread.copyWith(
            messages: [
              for (final m in thread.messages)
                messageIds.contains(m.id) ? m.seenAt(event.readAt) : m,
            ],
          ),
        );
      default:
    }
  }

  /// Deletes my message [id]; it stays as a marker. Returns `null` on
  /// success, or the error to show.
  Future<Object?> deleteMessage(int id) async {
    try {
      final marker = await ref.read(inboxRepositoryProvider).deleteMessage(id);
      if (!ref.mounted) return null;
      final thread = state.value;
      if (thread != null) {
        state = AsyncData(thread.copyWith(messages: _replace(thread, marker)));
      }
      return null;
    } catch (e) {
      return e;
    }
  }

  /// Uploads [files], then sends them with [body]. Returns `null` on
  /// success, or the error to show.
  Future<Object?> send(String body, {List<DraftFile> files = const []}) async {
    final repository = ref.read(inboxRepositoryProvider);
    final attachments = ref.read(attachmentsRepositoryProvider);
    try {
      final message = await repository.send(
        contact,
        body,
        attachmentIds: await attachments.uploadAll(files),
      );
      if (!ref.mounted) return null;
      final thread = state.value;
      if (thread != null) {
        state = AsyncData(thread.copyWith(messages: _merge(thread, message)));
      }
      return null;
    } catch (e) {
      return e;
    }
  }

  /// Prepends the previous page. Returns the error to show, if any.
  Future<Object?> loadOlder() async {
    final thread = state.value;
    if (thread == null || !thread.hasMore || thread.loadingOlder) return null;
    state = AsyncData(thread.copyWith(loadingOlder: true));
    try {
      final page = await ref
          .read(inboxRepositoryProvider)
          .messages(contact, beforeId: thread.messages.first.id);
      if (!ref.mounted) return null;
      final current = state.value ?? thread;
      state = AsyncData(
        current.copyWith(
          messages: [...page.messages, ...current.messages],
          hasMore: page.hasMore,
          loadingOlder: false,
        ),
      );
      return null;
    } catch (e) {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? thread).copyWith(loadingOlder: false),
        );
      }
      return e;
    }
  }

  /// One mark-read call at a time; a request during one runs once after.
  /// Failures are ignored: the next open or message retries.
  Future<void> _markRead() async {
    if (_marking) {
      _markAgain = true;
      return;
    }
    _marking = true;
    try {
      do {
        _markAgain = false;
        await ref.read(inboxRepositoryProvider).markRead(contact);
      } while (_markAgain && ref.mounted);
    } catch (_) {
      // Ignored (see above).
    } finally {
      _marking = false;
    }
  }

  static List<Message> _replace(ThreadState thread, Message message) => [
    for (final m in thread.messages) m.id == message.id ? message : m,
  ];

  static List<Message> _merge(ThreadState thread, Message message) {
    if (thread.messages.any((m) => m.id == message.id)) return thread.messages;
    return [...thread.messages, message]..sort((a, b) => a.id.compareTo(b.id));
  }
}
