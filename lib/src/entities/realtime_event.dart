import 'account_ref.dart';
import 'message.dart';

/// Something that happened, pushed to connected clients.
sealed class RealtimeEvent {
  const RealtimeEvent();

  /// The accounts that must hear about it.
  Set<AccountRef> get audience;
}

/// [message] was sent: its recipient sees it arrive, its sender's other
/// tabs see it too.
final class MessageSent extends RealtimeEvent {
  const MessageSent(this.message);

  final Message message;

  @override
  Set<AccountRef> get audience => {message.sender, message.recipient};
}

/// [reader] saw [messageIds], all sent to them by [sender], at [readAt]:
/// the sender gets "seen" receipts, the reader's other tabs clear badges.
final class MessagesRead extends RealtimeEvent {
  const MessagesRead({
    required this.reader,
    required this.sender,
    required this.messageIds,
    required this.readAt,
  });

  final AccountRef reader;
  final AccountRef sender;
  final List<int> messageIds;
  final DateTime readAt;

  @override
  Set<AccountRef> get audience => {reader, sender};
}

/// [account] came online or went offline; [lastSeenAt] is set for users
/// (admins don't record it). Sent to everyone in their workspace.
final class PresenceChanged extends RealtimeEvent {
  const PresenceChanged({
    required this.account,
    required this.online,
    required this.audience,
    this.lastSeenAt,
  });

  final AccountRef account;
  final bool online;
  final DateTime? lastSeenAt;

  @override
  final Set<AccountRef> audience;
}

/// [account] was deactivated: its open sockets are told, then closed, so
/// every app it is signed into logs out at once.
final class AccountDeactivated extends RealtimeEvent {
  const AccountDeactivated(this.account);

  final AccountRef account;

  @override
  Set<AccountRef> get audience => {account};
}
