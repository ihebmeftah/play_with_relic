import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/account_ref.dart';
import '../entities/message.dart';
import '../entities/role.dart';
import '../models/models.dart';

/// Data-access contract for direct messages.
abstract interface class MessageRepository {
  /// Inserts [message] (its `id` is ignored).
  Future<Message> create(Message message);

  Future<Message?> findById(int id);

  /// Marks message [id] as deleted at [at] (the row and its content stay).
  Future<Message> markDeleted(int id, DateTime at);

  /// Up to [limit] messages of conversation [conversationKey], newest
  /// first, older than [beforeId] when given.
  Future<List<Message>> findConversation(
    String conversationKey, {
    int? beforeId,
    required int limit,
  });

  /// The newest message of every conversation [account] takes part in.
  Future<List<Message>> lastOfEachConversation(AccountRef account);

  /// Every message sent to [account] that it hasn't seen (deleted ones
  /// don't count).
  Future<List<Message>> findUnreadFor(AccountRef account);

  /// Marks the unseen messages of [conversationKey] sent to [recipient] as
  /// read at [readAt]; returns their ids (empty if there were none).
  Future<List<int>> markRead(
    String conversationKey,
    AccountRef recipient,
    DateTime readAt,
  );
}

/// PostgreSQL implementation using `package:orm` (raw SQL where the typed
/// API can't express it: DISTINCT ON and a bulk UPDATE).
class OrmMessageRepository implements MessageRepository {
  OrmMessageRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Message> create(Message m) async {
    final row = await _db.messages.create(
      orgAdminId: m.orgAdminId,
      conversationKey: AccountRef.conversationKey(m.sender, m.recipient),
      senderAdminId: m.sender.role == Role.admin ? m.sender.id : null,
      senderUserId: m.sender.role == Role.user ? m.sender.id : null,
      recipientAdminId: m.recipient.role == Role.admin ? m.recipient.id : null,
      recipientUserId: m.recipient.role == Role.user ? m.recipient.id : null,
      body: m.body,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<Message?> findById(int id) async =>
      (await _db.messages.get(id))?.toEntity();

  @override
  Future<Message> markDeleted(int id, DateTime at) async {
    final row = await _db.messages.update(id, deletedAt: at);
    if (row == null) throw NotFoundException('Message $id not found');
    return row.toEntity();
  }

  @override
  Future<List<Message>> findConversation(
    String conversationKey, {
    int? beforeId,
    required int limit,
  }) async {
    final rows = await _db.messages
        .where(
          conversationKey: eq(conversationKey),
          id: beforeId == null ? null : lt(beforeId),
        )
        .orderBy(id: desc)
        .limit(limit)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<Message>> lastOfEachConversation(AccountRef account) async {
    final (sender, recipient) = _columns(account.role);
    final result = await _db.session.run(
      'SELECT DISTINCT ON ("conversation_key") "id" FROM "messages" '
      'WHERE "$sender" = \$1 OR "$recipient" = \$1 '
      'ORDER BY "conversation_key", "id" DESC',
      parameters: [account.id],
    );
    final ids = [for (final row in result.rows) (row[0] as num).toInt()];
    if (ids.isEmpty) return const [];
    final rows = await _db.messages.where(id: oneOf(ids)).all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<Message>> findUnreadFor(AccountRef account) async {
    final rows =
        await (account.role == Role.admin
                ? _db.messages.where(
                    recipientAdminId: eq<int?>(account.id),
                    readAt: eq<DateTime?>(null),
                    deletedAt: eq<DateTime?>(null),
                  )
                : _db.messages.where(
                    recipientUserId: eq<int?>(account.id),
                    readAt: eq<DateTime?>(null),
                    deletedAt: eq<DateTime?>(null),
                  ))
            .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<int>> markRead(
    String conversationKey,
    AccountRef recipient,
    DateTime readAt,
  ) async {
    final (_, column) = _columns(recipient.role);
    final result = await _db.session.run(
      'UPDATE "messages" SET "read_at" = \$1 '
      'WHERE "conversation_key" = \$2 AND "$column" = \$3 '
      'AND "read_at" IS NULL AND "deleted_at" IS NULL RETURNING "id"',
      parameters: [readAt, conversationKey, recipient.id],
    );
    return [for (final row in result.rows) (row[0] as num).toInt()]..sort();
  }

  /// (sender column, recipient column) for an account of [role].
  static (String, String) _columns(Role role) => role == Role.admin
      ? ('sender_admin_id', 'recipient_admin_id')
      : ('sender_user_id', 'recipient_user_id');
}

extension on MessageRow {
  Message toEntity() => Message(
    id: id,
    orgAdminId: orgAdminId,
    sender: senderAdminId != null
        ? AccountRef(role: Role.admin, id: senderAdminId!)
        : AccountRef(role: Role.user, id: senderUserId!),
    recipient: recipientAdminId != null
        ? AccountRef(role: Role.admin, id: recipientAdminId!)
        : AccountRef(role: Role.user, id: recipientUserId!),
    body: body,
    createdAt: createdAt,
    readAt: readAt,
    deletedAt: deletedAt,
  );
}
