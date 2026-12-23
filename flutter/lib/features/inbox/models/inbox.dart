import 'package:json_annotation/json_annotation.dart';

import '../../attachments/models/attachment.dart';
import '../../auth/models/user.dart';

part 'inbox.g.dart';

/// One account: ids repeat across admins and users, so it is always
/// [role] + [id]. Value-equal (keys providers, compares senders).
@JsonSerializable(createToJson: false)
class AccountRef {
  const AccountRef({required this.role, required this.id});

  factory AccountRef.fromJson(Map<String, dynamic> json) =>
      _$AccountRefFromJson(json);

  /// The signed-in [user] as an account.
  factory AccountRef.of(User user) => AccountRef(role: user.role, id: user.id);

  /// Parses [key] (`user:5`); `null` if malformed.
  static AccountRef? tryParse(String? key) {
    final parts = key?.split(':');
    if (parts == null || parts.length != 2) return null;
    final role = switch (parts[0]) {
      'admin' => UserRole.admin,
      'user' => UserRole.user,
      _ => null,
    };
    final id = int.tryParse(parts[1]);
    return role == null || id == null ? null : AccountRef(role: role, id: id);
  }

  @JsonKey(unknownEnumValue: UserRole.unknown)
  final UserRole role;
  final int id;

  /// `admin:1` / `user:5` (URL `?contact=` value).
  String get key => '${role.name}:$id';

  @override
  bool operator ==(Object other) =>
      other is AccountRef && other.role == role && other.id == id;

  @override
  int get hashCode => Object.hash(role, id);

  @override
  String toString() => key;
}

/// Someone in the signed-in account's workspace, with their presence when
/// the list was loaded ([online], [lastSeenAt] for users) and whether they
/// can be messaged ([canMessage]: not deactivated, and has the inbox).
@JsonSerializable(createToJson: false)
class Contact {
  const Contact({
    required this.role,
    required this.id,
    required this.name,
    required this.email,
    this.online = false,
    this.lastSeenAt,
    this.isActive = true,
    this.canMessage = true,
    this.avatarUrl,
  });

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);

  @JsonKey(unknownEnumValue: UserRole.unknown)
  final UserRole role;
  final int id;
  final String name;
  final String email;
  @JsonKey(defaultValue: false)
  final bool online;
  final DateTime? lastSeenAt;
  @JsonKey(defaultValue: true)
  final bool isActive;
  @JsonKey(defaultValue: true)
  final bool canMessage;

  /// Profile photo path on the API (`/api/v1/avatars/...`); `null` = none.
  final String? avatarUrl;

  AccountRef get ref => AccountRef(role: role, id: id);

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();
}

/// A direct message. [readAt] `null` = the recipient hasn't seen it.
/// [deletedAt] set = its sender deleted it: no [body], no [attachments].
@JsonSerializable(createToJson: false)
class Message {
  const Message({
    required this.id,
    required this.sender,
    required this.recipient,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.deletedAt,
    this.attachments = const [],
  });

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);

  final int id;
  final AccountRef sender;
  final AccountRef recipient;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? deletedAt;
  @JsonKey(defaultValue: <Attachment>[])
  final List<Attachment> attachments;

  bool get seen => readAt != null;
  bool get deleted => deletedAt != null;

  /// One line for the conversation list.
  String get preview {
    if (deleted) return 'Message deleted';
    if (body.isNotEmpty) return body;
    return switch (attachments.firstOrNull) {
      null => '',
      Attachment(isVoice: true) => '🎤 Voice message',
      final a => '📎 ${a.fileName}',
    };
  }

  /// The other side of this message, seen from [me].
  AccountRef other(AccountRef me) => sender == me ? recipient : sender;

  Message seenAt(DateTime at) => Message(
    id: id,
    sender: sender,
    recipient: recipient,
    body: body,
    createdAt: createdAt,
    readAt: at,
    deletedAt: deletedAt,
    attachments: attachments,
  );
}

/// One inbox row: a contact, the last message exchanged and how many of
/// their messages the signed-in account hasn't seen.
@JsonSerializable(createToJson: false)
class Conversation {
  const Conversation({
    required this.contact,
    this.lastMessage,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);

  final Contact contact;
  final Message? lastMessage;
  final int unreadCount;

  Conversation copyWith({Message? lastMessage, int? unreadCount}) =>
      Conversation(
        contact: contact,
        lastMessage: lastMessage ?? this.lastMessage,
        unreadCount: unreadCount ?? this.unreadCount,
      );
}

/// A page of a conversation (oldest first) and whether older ones exist.
class MessagePage {
  const MessagePage({required this.messages, required this.hasMore});

  factory MessagePage.fromJson(Map<String, dynamic> json) => MessagePage(
    messages: [
      for (final m in json['data'] as List)
        Message.fromJson(m as Map<String, dynamic>),
    ],
    hasMore: (json['meta'] as Map<String, dynamic>)['hasMore'] as bool,
  );

  final List<Message> messages;
  final bool hasMore;
}

/// `{count}` of `GET /inbox/unread-count`.
@JsonSerializable(createToJson: false)
class UnreadCount {
  const UnreadCount({required this.count});

  factory UnreadCount.fromJson(Map<String, dynamic> json) =>
      _$UnreadCountFromJson(json);

  final int count;
}

/// Body of `POST .../messages`.
class SendMessageRequest {
  const SendMessageRequest(this.body, {this.attachmentIds = const []});

  final String body;

  /// Uploaded files to send with it.
  final List<int> attachmentIds;

  Map<String, dynamic> toJson() => {
    'body': body,
    if (attachmentIds.isNotEmpty) 'attachmentIds': attachmentIds,
  };
}

/// Something pushed by the realtime socket.
sealed class InboxEvent {
  const InboxEvent();

  /// Parses a server frame; `null` for frames the app ignores.
  static InboxEvent? tryParse(Map<String, dynamic> frame) {
    final data = frame['data'];
    return switch (frame['type']) {
      'message' when data is Map<String, dynamic> => MessageReceived(
        Message.fromJson(data),
      ),
      'messageDeleted' when data is Map<String, dynamic> => MessageDeleted(
        Message.fromJson(data),
      ),
      'read' when data is Map<String, dynamic> => MessagesSeen(
        reader: AccountRef.fromJson(data['reader'] as Map<String, dynamic>),
        sender: AccountRef.fromJson(data['sender'] as Map<String, dynamic>),
        messageIds: {for (final id in data['messageIds'] as List) id as int},
        readAt: DateTime.parse(data['readAt'] as String),
      ),
      'presence' when data is Map<String, dynamic> => PresenceUpdate(
        account: AccountRef.fromJson(data['account'] as Map<String, dynamic>),
        online: data['online'] as bool,
        lastSeenAt: switch (data['lastSeenAt']) {
          final String at => DateTime.parse(at),
          _ => null,
        },
      ),
      'deactivated' => const AccountDeactivated(),
      'sessions' => SessionsChanged(
        reason: switch (data) {
          {'reason': 'created'} => SessionsChangeReason.created,
          _ => SessionsChangeReason.revoked,
        },
        device: data is Map<String, dynamic> ? data['device'] as String? : null,
        location: data is Map<String, dynamic>
            ? data['location'] as String?
            : null,
      ),
      'sessionRevoked' => const SessionRevoked(),
      'account' => const AccountChanged(),
      _ => null,
    };
  }
}

/// A message was sent (to or by the signed-in account).
final class MessageReceived extends InboxEvent {
  const MessageReceived(this.message);

  final Message message;
}

/// [message] was deleted by its sender (it is now only a marker).
final class MessageDeleted extends InboxEvent {
  const MessageDeleted(this.message);

  final Message message;
}

/// [reader] saw [messageIds], sent to them by [sender].
final class MessagesSeen extends InboxEvent {
  const MessagesSeen({
    required this.reader,
    required this.sender,
    required this.messageIds,
    required this.readAt,
  });

  final AccountRef reader;
  final AccountRef sender;
  final Set<int> messageIds;
  final DateTime readAt;
}

/// [account] came online or went offline ([lastSeenAt]: users only).
final class PresenceUpdate extends InboxEvent {
  const PresenceUpdate({
    required this.account,
    required this.online,
    this.lastSeenAt,
  });

  final AccountRef account;
  final bool online;
  final DateTime? lastSeenAt;
}

/// The signed-in account was deactivated by its admin: sign out now.
final class AccountDeactivated extends InboxEvent {
  const AccountDeactivated();
}

/// Why the signed-in account's session list changed.
enum SessionsChangeReason { created, revoked }

/// One of the signed-in account's sessions was created (a sign-in on
/// another device: [device], [location]) or ended: refresh the list.
final class SessionsChanged extends InboxEvent {
  const SessionsChanged({required this.reason, this.device, this.location});

  final SessionsChangeReason reason;
  final String? device;
  final String? location;
}

/// This session was ended from another device: sign out now.
final class SessionRevoked extends InboxEvent {
  const SessionRevoked();
}

/// The admin changed the signed-in account (permissions, name, …):
/// reload it (`/auth/me`) so pages and buttons follow.
final class AccountChanged extends InboxEvent {
  const AccountChanged();
}

/// Someone's presence: online now, or when last seen (`null` = unknown).
class Presence {
  const Presence({required this.online, this.lastSeenAt});

  final bool online;
  final DateTime? lastSeenAt;
}
