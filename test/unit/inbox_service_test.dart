import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/realtime_event.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/entities/attachment.dart';
import 'package:play_with_relic/src/services/attachment_service.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:play_with_relic/src/services/inbox_service.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';
import '../support/fake_admin_repository.dart';
import '../support/fake_message_repository.dart';
import '../support/fake_user_repository.dart';

class RecordingPublisher implements RealtimePublisher {
  final events = <RealtimeEvent>[];

  @override
  void publish(RealtimeEvent event) => events.add(event);
}

void main() {
  late FakeAdminRepository admins;
  late FakeUserRepository users;
  late RecordingPublisher published;
  late AttachmentService attachments;
  late InboxService service;
  late AccountRef boss; // admin 1
  late AccountRef ada; // user of admin 1
  late AccountRef bob; // user of admin 1
  late AccountRef stranger; // user of admin 2

  AccountRef admin(int id) => AccountRef(role: Role.admin, id: id);
  AccountRef user(int id) => AccountRef(role: Role.user, id: id);

  setUp(() async {
    admins = FakeAdminRepository();
    users = FakeUserRepository();
    published = RecordingPublisher();
    attachments = fakeAttachments();
    service = InboxService(
      FakeMessageRepository(),
      admins,
      users,
      attachments,
      publisher: published,
    );
    final a1 = await admins.create(
      name: 'Boss',
      email: 'boss@x.io',
      passwordHash: 'h',
    );
    final a2 = await admins.create(
      name: 'Other',
      email: 'other@x.io',
      passwordHash: 'h',
    );
    Future<AccountRef> member(String name, int adminId) async => user(
      (await users.create(
        name: name,
        email: '${name.toLowerCase()}@x.io',
        passwordHash: 'h',
        adminId: adminId,
      )).id,
    );
    boss = admin(a1.id);
    ada = await member('Ada', a1.id);
    bob = await member('Bob', a1.id);
    stranger = await member('Zed', a2.id);
  });

  test('contacts: the workspace admin and users, not me', () async {
    final rows = await service.conversations(ada);
    expect(rows.map((r) => r.contact.name), ['Bob', 'Boss']);
    expect(rows.every((r) => r.lastMessage == null && r.unread == 0), isTrue);

    final forBoss = await service.conversations(boss);
    expect(forBoss.map((r) => r.contact.name), ['Ada', 'Bob']);
  });

  test('send publishes; unread counts; recent first', () async {
    await service.send(ada, boss, 'hi boss');
    await service.send(bob, boss, 'one');
    final last = await service.send(bob, boss, 'two');

    expect(published.events.whereType<MessageSent>().length, 3);
    expect(published.events.last.audience, {bob, boss});

    final rows = await service.conversations(boss);
    expect(rows.first.contact.name, 'Bob');
    expect(rows.first.lastMessage?.id, last.id);
    expect(rows.first.unread, 2);
    expect(rows.last.unread, 1);
    expect(await service.unreadCount(boss), 3);
    expect(await service.unreadCount(bob), 0);
  });

  test('markRead marks only the contact\'s messages and notifies', () async {
    final m1 = await service.send(ada, boss, 'a');
    await service.send(boss, ada, 'reply'); // sent by boss: not boss's unread
    final m3 = await service.send(ada, boss, 'b');
    published.events.clear();

    final result = await service.markRead(boss, ada);
    expect(result.messageIds, [m1.id, m3.id]);
    final event = published.events.single as MessagesRead;
    expect(event.reader, boss);
    expect(event.sender, ada);
    expect(await service.unreadCount(boss), 0);
    expect(await service.unreadCount(ada), 1);

    // Nothing left: no event.
    expect((await service.markRead(boss, ada)).messageIds, isEmpty);
    expect(published.events, hasLength(1));
  });

  test('messages pages oldest-first with hasMore', () async {
    for (var i = 1; i <= 5; i++) {
      await service.send(i.isEven ? ada : bob, i.isEven ? bob : ada, 'm$i');
    }
    var page = await service.messages(ada, bob, limit: 3);
    expect(page.messages.map((m) => m.body), ['m3', 'm4', 'm5']);
    expect(page.hasMore, isTrue);

    page = await service.messages(
      ada,
      bob,
      beforeId: page.messages.first.id,
      limit: 3,
    );
    expect(page.messages.map((m) => m.body), ['m1', 'm2']);
    expect(page.hasMore, isFalse);

    expect(
      () => service.messages(ada, bob, limit: 0),
      throwsA(isA<ValidationException>()),
    );
  });

  test('outside the workspace, myself or a wrong role is 404', () async {
    for (final target in [stranger, ada, admin(2), user(999)]) {
      expect(
        () => service.send(ada, target, 'x'),
        throwsA(isA<NotFoundException>()),
        reason: target.key,
      );
    }
    expect(
      () => service.messages(stranger, boss),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('delete: a marker for both sides, unread drops, sender only', () async {
    final file = await attachments.upload(
      ada,
      1,
      bytes: [1, 2],
      kind: AttachmentKind.file,
      fileName: 'a.txt',
    );
    final m = await service.send(ada, bob, '', attachmentIds: [file.id]);
    expect(m.attachments.single.fileName, 'a.txt');
    expect((await service.attachment(bob, m.id, file.id)).bytes, [1, 2]);
    expect(
      () => service.attachment(boss, m.id, file.id),
      throwsA(isA<NotFoundException>()),
    );
    expect(() => service.delete(bob, m.id), throwsA(isA<ForbiddenException>()));
    expect(() => service.delete(boss, m.id), throwsA(isA<NotFoundException>()));
    expect(await service.unreadCount(bob), 1);
    published.events.clear();

    expect((await service.delete(ada, m.id)).isDeleted, isTrue);
    expect(published.events.single, isA<MessageDeleted>());
    expect(published.events.single.audience, {ada, bob});
    expect(await service.unreadCount(bob), 0);
    expect((await service.markRead(bob, ada)).messageIds, isEmpty);
    final page = await service.messages(bob, ada);
    expect(page.messages.single.isDeleted, isTrue);
    expect(page.messages.single.attachments, isEmpty);
    expect(
      () => service.attachment(ada, m.id, file.id),
      throwsA(isA<NotFoundException>()),
    );

    await service.delete(ada, m.id); // again: no second event
    expect(published.events, hasLength(1));
  });

  test('a deleted account is 401', () async {
    await users.delete(ada.id);
    expect(
      () => service.conversations(ada),
      throwsA(isA<UnauthorizedException>()),
    );
  });
}
