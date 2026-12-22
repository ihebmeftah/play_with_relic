import 'account_ref.dart';
import 'message.dart';

/// Something that happened in the inbox, pushed to connected clients.
sealed class InboxEvent {
  const InboxEvent();

  /// The accounts that must hear about it.
  Set<AccountRef> get audience;
}

/// [message] was sent: its recipient sees it arrive, its sender's other
/// tabs see it too.
final class MessageSent extends InboxEvent {
  const MessageSent(this.message);

  final Message message;

  @override
  Set<AccountRef> get audience => {message.sender, message.recipient};
}

/// [reader] saw [messageIds], all sent to them by [sender], at [readAt]:
/// the sender gets "seen" receipts, the reader's other tabs clear badges.
final class MessagesRead extends InboxEvent {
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
