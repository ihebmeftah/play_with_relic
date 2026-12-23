import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/message.dart';
import 'package:play_with_relic/src/repositories/message_repository.dart';

/// In-memory [MessageRepository] for unit tests (no DB).
class FakeMessageRepository implements MessageRepository {
  final rows = <int, Message>{};
  var _nextId = 1;

  String _key(Message m) => AccountRef.conversationKey(m.sender, m.recipient);

  @override
  Future<Message> create(Message message) async {
    final m = message.copyWith(id: _nextId++, createdAt: DateTime.now());
    return rows[m.id] = m;
  }

  @override
  Future<Message?> findById(int id) async => rows[id];

  @override
  Future<Message> markDeleted(int id, DateTime at) async =>
      rows[id] = rows[id]!.copyWith(deletedAt: at);

  @override
  Future<List<Message>> findConversation(
    String conversationKey, {
    int? beforeId,
    required int limit,
  }) async =>
      (rows.values
              .where(
                (m) =>
                    _key(m) == conversationKey &&
                    (beforeId == null || m.id < beforeId),
              )
              .toList()
            ..sort((a, b) => b.id.compareTo(a.id)))
          .take(limit)
          .toList();

  @override
  Future<List<Message>> lastOfEachConversation(AccountRef account) async {
    final last = <String, Message>{};
    for (final m in rows.values) {
      if (m.sender != account && m.recipient != account) continue;
      final current = last[_key(m)];
      if (current == null || m.id > current.id) last[_key(m)] = m;
    }
    return last.values.toList();
  }

  @override
  Future<List<Message>> findUnreadFor(AccountRef account) async => rows.values
      .where((m) => m.recipient == account && m.readAt == null && !m.isDeleted)
      .toList();

  @override
  Future<List<int>> markRead(
    String conversationKey,
    AccountRef recipient,
    DateTime readAt,
  ) async {
    final ids = <int>[];
    for (final m in rows.values.toList()) {
      if (_key(m) == conversationKey &&
          m.recipient == recipient &&
          m.readAt == null &&
          !m.isDeleted) {
        rows[m.id] = m.copyWith(readAt: readAt);
        ids.add(m.id);
      }
    }
    return ids..sort();
  }
}
