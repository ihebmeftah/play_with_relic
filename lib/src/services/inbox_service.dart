import '../core/exceptions/app_exception.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/inbox_event.dart';
import '../entities/message.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/message_repository.dart';
import '../repositories/user_repository.dart';
import 'inbox_publisher.dart';

/// One inbox row: a contact, the last message exchanged and how many of
/// their messages the caller hasn't seen.
typedef Conversation = ({Account contact, Message? lastMessage, int unread});

/// One page of a conversation, oldest first.
typedef MessagePage = ({List<Message> messages, bool hasMore});

/// Direct messages inside a workspace: an admin and all of their users can
/// message each other (both roles). Anyone outside the caller's workspace,
/// or the caller themselves, is "not found". Every change is pushed through
/// [InboxPublisher]. Knows nothing about HTTP.
class InboxService {
  InboxService(
    this._messages,
    this._admins,
    this._users, {
    this._publisher = const NoopInboxPublisher(),
  });

  final MessageRepository _messages;
  final AdminRepository _admins;
  final UserRepository _users;
  final InboxPublisher _publisher;

  static const defaultPageSize = 50;
  static const maxPageSize = 100;

  /// Everyone [me] can message, each with the last message and unread
  /// count: most recent conversation first, then people never messaged
  /// by name.
  Future<List<Conversation>> conversations(AccountRef me) async {
    final contacts = await _contacts(me);
    final last = {
      for (final m in await _messages.lastOfEachConversation(me))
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
      messages: newestFirst.take(limit).toList().reversed.toList(),
      hasMore: newestFirst.length > limit,
    );
  }

  /// Sends [body] (already validated) from [me] to [contact].
  Future<Message> send(AccountRef me, AccountRef contact, String body) async {
    await _contact(me, contact);
    final message = await _messages.create(
      Message(
        id: 0,
        orgAdminId: await _orgOf(me),
        sender: me,
        recipient: contact,
        body: body,
        createdAt: DateTime.now(),
      ),
    );
    _publisher.publish(MessageSent(message));
    return message;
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

  /// The admin who owns [me]'s workspace. A deleted account is 401.
  Future<int> _orgOf(AccountRef me) async {
    switch (me.role) {
      case Role.admin:
        if (await _admins.findById(me.id) == null) throw _gone;
        return me.id;
      case Role.user:
        final user = await _users.findById(me.id);
        if (user == null) throw _gone;
        return user.adminId;
    }
  }

  /// Everyone in [me]'s workspace but [me]: its admin and its users.
  Future<List<Account>> _contacts(AccountRef me) async {
    final org = await _orgOf(me);
    final admin = await _admins.findById(org);
    return [
      if (admin != null && me != AccountRef(role: Role.admin, id: org))
        AdminAccount(admin),
      for (final u in await _users.findAllByAdmin(org))
        if (me != AccountRef(role: Role.user, id: u.id)) UserAccount(u),
    ];
  }

  /// [contact] if they are in [me]'s workspace and not [me]; else 404.
  Future<Account> _contact(AccountRef me, AccountRef contact) async {
    if (contact != me) {
      final org = await _orgOf(me);
      switch (contact.role) {
        case Role.admin:
          if (contact.id == org) {
            final admin = await _admins.findById(org);
            if (admin != null) return AdminAccount(admin);
          }
        case Role.user:
          final user = await _users.findById(contact.id);
          if (user != null && user.adminId == org) return UserAccount(user);
      }
    }
    throw NotFoundException(
      'Contact ${contact.role.name} ${contact.id} not found',
    );
  }

  static AccountRef _ref(Account a) => AccountRef(role: a.role, id: a.id);

  static const _gone = UnauthorizedException('Account no longer exists');
}
