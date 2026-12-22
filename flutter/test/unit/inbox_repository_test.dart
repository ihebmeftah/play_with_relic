import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/inbox/data/inbox_repository.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';

import '../support/fakes.dart';

void main() {
  late FakeInboxApi api;
  late InboxRepository repo;
  const ada = AccountRef(role: UserRole.user, id: 5);

  setUp(() {
    api = FakeInboxApi();
    repo = InboxRepository(api);
  });

  test('messages sends role, id, cursor and page size', () async {
    late Map<String, Object?> args;
    api.onMessages = (a) async {
      args = a;
      return const MessagePage(messages: [], hasMore: false);
    };
    await repo.messages(ada, beforeId: 40);
    expect(args, {
      'role': 'user',
      'id': 5,
      'beforeId': 40,
      'limit': InboxRepository.pageSize,
    });
  });

  test('send trims; markRead and unreadCount hit the API', () async {
    String? body;
    api.onSend = (b) async {
      body = b;
      return ApiResponse(
        data: Message(
          id: 1,
          sender: testMe,
          recipient: ada,
          body: b,
          createdAt: DateTime.utc(2026),
        ),
      );
    };
    await repo.send(ada, '  hi  ');
    expect(body, 'hi');
    await repo.markRead(ada);
    expect(await repo.unreadCount(), 4);
    expect(api.calls, ['send user:5', 'read user:5', 'unreadCount']);
  });

  test('errors become ApiException', () async {
    final options = RequestOptions(path: '/api/v1/inbox');
    api.onMessages = (_) async => throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 404,
        data: {
          'error': {'status': 404, 'message': 'Contact not found'},
        },
      ),
    );
    await expectLater(
      repo.messages(ada),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.notFound,
        ),
      ),
    );
  });

  test('parses messages, pages and socket frames', () {
    final page = MessagePage.fromJson({
      'data': [
        {
          'id': 3,
          'sender': {'role': 'user', 'id': 5},
          'recipient': {'role': 'admin', 'id': 1},
          'body': 'Hi',
          'createdAt': '2026-01-01T10:00:00Z',
          'readAt': null,
        },
      ],
      'meta': {'hasMore': true},
    });
    expect(page.hasMore, isTrue);
    final m = page.messages.single;
    expect(m.sender, ada);
    expect(m.seen, isFalse);
    expect(m.other(ada), const AccountRef(role: UserRole.admin, id: 1));

    final read = InboxEvent.tryParse({
      'type': 'read',
      'data': {
        'reader': {'role': 'admin', 'id': 1},
        'sender': {'role': 'user', 'id': 5},
        'messageIds': [3, 4],
        'readAt': '2026-01-01T10:05:00Z',
      },
    });
    expect(read, isA<MessagesSeen>());
    expect((read! as MessagesSeen).messageIds, {3, 4});
    expect(InboxEvent.tryParse({'type': 'pong'}), isNull);

    expect(AccountRef.tryParse('user:5'), ada);
    expect(AccountRef.tryParse('robot:5'), isNull);
    expect(AccountRef.tryParse('user'), isNull);
  });
}
