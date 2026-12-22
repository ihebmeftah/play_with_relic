import '../../../core/network/api_exception.dart';
import '../models/inbox.dart';
import 'inbox_api.dart';

/// Inbox use cases over [InboxApi]. Throws only [ApiException].
class InboxRepository {
  InboxRepository(this._api);

  final InboxApi _api;

  static const pageSize = 50;

  Future<List<Conversation>> conversations() =>
      _guard(() async => (await _api.conversations()).data);

  Future<int> unreadCount() =>
      _guard(() async => (await _api.unreadCount()).data.count);

  Future<MessagePage> messages(AccountRef contact, {int? beforeId}) => _guard(
    () => _api.messages(
      contact.role.name,
      contact.id,
      beforeId: beforeId,
      limit: pageSize,
    ),
  );

  Future<Message> send(AccountRef contact, String body) => _guard(
    () async => (await _api.send(
      contact.role.name,
      contact.id,
      SendMessageRequest(body.trim()),
    )).data,
  );

  Future<void> markRead(AccountRef contact) =>
      _guard(() => _api.markRead(contact.role.name, contact.id));

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
