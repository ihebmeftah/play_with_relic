import '../core/exceptions/app_exception.dart';
import '../entities/permission.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../entities/realtime_event.dart';
import '../entities/message.dart';
import '../repositories/admin_repository.dart';
import '../repositories/message_repository.dart';
import '../repositories/user_repository.dart';
import 'attachment_service.dart';
import 'realtime.dart';
import 'workspace.dart';

/// One inbox row: a contact (and whether they are online), the last
/// message exchanged and how many of their messages the caller hasn't seen.
typedef Conversation = ({
  Account contact,
  bool online,
  Message? lastMessage,
  int unread,
});

/// One page of a conversation, oldest first.
typedef MessagePage = ({List<Message> messages, bool hasMore});

/// Direct messages inside a workspace: an admin and all of their users can
/// message each other (both roles). Anyone outside the caller's workspace,
/// or the caller themselves, is "not found". A deactivated user stays in
/// the list (history) but can't be messaged (409). Every change is pushed
/// through [RealtimePublisher]. Knows nothing about HTTP.
///
/// The `inbox` permission (admins always have it) is about messaging only:
/// a user without it stays in everyone's list, with their presence and the
/// past conversation, but can't be messaged (409). The caller's own
/// permission is checked by the routes.
class InboxService {
  InboxService(
    this._messages,
    AdminRepository admins,
    UserRepository users,
    this._attachments, {
    this._publisher = const NoopRealtimePublisher(),
    this._presence = const NoPresence(),
  }) : _workspace = Workspace(admins, users);

  final MessageRepository _messages;
  final Workspace _workspace;
  final AttachmentService _attachments;
  final RealtimePublisher _publisher;
  final PresenceRegistry _presence;

  static const defaultPageSize = 50;
  static const maxPageSize = 100;

  /// Everyone else in the workspace, each with the last message and unread
  /// count: most recent conversation first, then people never messaged
  /// by name.
  Future<List<Conversation>> conversations(AccountRef me) async {
    final contacts = await _contacts(me);
    final last = {
      for (final m in await _withAttachments(
        await _messages.lastOfEachConversation(me),
      ))
        AccountRef.conversationKey(m.sender, m.recipient): m,
    };
    final unread = <String, int>{};
    for (final m in await _messages.findUnreadFor(me)) {
      unread.update(m.sender.key, (n) => n + 1, ifAbsent: () => 1);
    }
    final rows = [
      for (final c in contacts)
        (
          contact: c,
          online: _presence.isOnline(_ref(c)),
          lastMessage: last[AccountRef.conversationKey(me, _ref(c))],
          unread: unread[_ref(c).key] ?? 0,
        ),
    ];
    rows.sort((a, b) {
      final (la, lb) = (a.lastMessage, b.lastMessage);
      if (la != null && lb != null) return lb.id.compareTo(la.id);
      if (la != null) return -1;
      if (lb != null) return 1;
      return a.contact.name.toLowerCase().compareTo(
        b.contact.name.toLowerCase(),
      );
    });
    return rows;
  }

  /// Messages sent to [me] and not seen yet, from people still in the
  /// workspace (the sidebar badge).
  Future<int> unreadCount(AccountRef me) async {
    final contacts = {for (final c in await _contacts(me)) _ref(c).key};
    return (await _messages.findUnreadFor(me))
        .where((m) => contacts.contains(m.sender.key))
        .length;
  }

  /// A page of the conversation with [contact], oldest first: the newest
  /// [limit] messages, or those before [beforeId].
  Future<MessagePage> messages(
    AccountRef me,
    AccountRef contact, {
    int? beforeId,
    int limit = defaultPageSize,
  }) async {
    if (limit < 1 || limit > maxPageSize) {
      throw ValidationException({
        'limit': 'Must be between 1 and $maxPageSize',
      });
    }
    await _contact(me, contact);
    final newestFirst = await _messages.findConversation(
      AccountRef.conversationKey(me, contact),
      beforeId: beforeId,
      limit: limit + 1,
    );
    return (
      messages: await _withAttachments(
        newestFirst.take(limit).toList().reversed.toList(),
      ),
      hasMore: newestFirst.length > limit,
    );
  }

  /// Sends [body] and [me]'s staged uploads [attachmentIds] (already
  /// validated: at least one of them) from [me] to [contact].
  Future<Message> send(
    AccountRef me,
    AccountRef contact,
    String body, {
    List<int> attachmentIds = const [],
  }) async {
    final recipient = await _contact(me, contact);
    if (!isActiveAccount(recipient)) {
      throw const ConflictException('This account is deactivated');
    }
    if (!recipient.can(Permission.inbox)) {
      throw const ConflictException('This person has no access to the inbox');
    }
    final files = await _attachments.staged(me, attachmentIds);
    final created = await _messages.create(
      Message(
        id: 0,
        orgAdminId: await _orgOf(me),
        sender: me,
        recipient: contact,
        body: body,
        createdAt: DateTime.now(),
      ),
    );
    await _attachments.link(files, AttachmentTarget.message, created.id);
    final [message] = await _withAttachments([created]);
    _publisher.publish(MessageSent(message));
    return message;
  }

  /// Deletes message [id], which [me] sent, for both sides: it stays in the
  /// conversation as a "deleted" marker without its content. Deleting it
  /// again changes nothing; someone else's message is 404 (403 for its
  /// recipient).
  Future<Message> delete(AccountRef me, int id) async {
    final message = await _mine(me, id);
    if (message.sender != me) {
      throw const ForbiddenException('You can only delete your own messages');
    }
    if (message.isDeleted) return message;
    final deleted = await _messages.markDeleted(id, DateTime.now().toUtc());
    _publisher.publish(MessageDeleted(deleted));
    return deleted;
  }

  /// File [attachmentId] of message [id], sent or received by [me]. Files
  /// of a deleted message are 404.
  Future<AttachmentContent> attachment(
    AccountRef me,
    int id,
    int attachmentId,
  ) async {
    if ((await _mine(me, id)).isDeleted) {
      throw NotFoundException('Attachment $attachmentId not found');
    }
    return _attachments.content(AttachmentTarget.message, id, attachmentId);
  }

  /// Marks every message [contact] sent to [me] as seen now. Returns the
  /// ids it changed (empty if all were seen already).
  Future<({List<int> messageIds, DateTime readAt})> markRead(
    AccountRef me,
    AccountRef contact,
  ) async {
    await _contact(me, contact);
    final readAt = DateTime.now().toUtc();
    final ids = await _messages.markRead(
      AccountRef.conversationKey(me, contact),
      me,
      readAt,
    );
    if (ids.isNotEmpty) {
      _publisher.publish(
        MessagesRead(
          reader: me,
          sender: contact,
          messageIds: ids,
          readAt: readAt,
        ),
      );
    }
    return (messageIds: ids, readAt: readAt);
  }

  Future<int> _orgOf(AccountRef me) => _workspace.orgOf(me);

  /// Message [id] if [me] sent or received it; else 404.
  Future<Message> _mine(AccountRef me, int id) async {
    final message = await _messages.findById(id);
    if (message == null || (message.sender != me && message.recipient != me)) {
      throw NotFoundException('Message $id not found');
    }
    return message;
  }

  /// [messages] with their files (none for deleted ones).
  Future<List<Message>> _withAttachments(List<Message> messages) async {
    final files = await _attachments.of(AttachmentTarget.message, [
      for (final m in messages)
        if (!m.isDeleted) m.id,
    ]);
    return [
      for (final m in messages)
        files[m.id] == null ? m : m.copyWith(attachments: files[m.id]!),
    ];
  }

  /// Everyone in [me]'s workspace but [me]: its admin and its users.
  Future<List<Account>> _contacts(AccountRef me) async => [
    for (final m in await _workspace.members(await _orgOf(me)))
      if (_ref(m) != me) m,
  ];

  /// [contact] if they are in [me]'s workspace and not [me]; else 404.
  Future<Account> _contact(AccountRef me, AccountRef contact) async {
    if (contact != me) {
      final org = await _orgOf(me);
      final found = await _workspace.find(contact);
      final inOrg = switch (found) {
        AdminAccount(:final admin) => admin.id == org,
        UserAccount(:final user) => user.adminId == org,
        null => false,
      };
      if (inOrg) return found!;
    }
    throw NotFoundException(
      'Contact ${contact.role.name} ${contact.id} not found',
    );
  }

  static AccountRef _ref(Account a) => refOf(a);
}
