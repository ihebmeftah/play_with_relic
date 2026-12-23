import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/attachment.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/attachment_service.dart';
import 'package:play_with_relic/src/services/attachment_storage.dart';
import 'package:test/test.dart';

import '../support/fake_attachments.dart';

void main() {
  const ada = AccountRef(role: Role.user, id: 5);
  const bob = AccountRef(role: Role.user, id: 6);
  const webm = [0x1A, 0x45, 0xDF, 0xA3, 0, 1];
  late FakeAttachmentRepository repo;
  late FakeAttachmentStorage storage;
  late DateTime now;
  late AttachmentService service;

  setUp(() {
    repo = FakeAttachmentRepository();
    storage = FakeAttachmentStorage();
    now = DateTime.utc(2026, 1, 10);
    service = AttachmentService(repo, storage, clock: () => now);
  });

  Future<Attachment> upload(AccountRef me, {String name = 'a.txt'}) =>
      service.upload(
        me,
        1,
        bytes: [1, 2, 3],
        kind: AttachmentKind.file,
        fileName: name,
        contentType: 'text/plain',
      );

  Matcher invalid(String field) => throwsA(
    isA<ValidationException>().having(
      (e) => (e.details! as Map).keys,
      'fields',
      [field],
    ),
  );

  test('upload: staged, sanitized name, safe type', () async {
    final a = await service.upload(
      ada,
      1,
      bytes: [1],
      kind: AttachmentKind.file,
      fileName: '../../etc/pass\u0000wd',
      contentType: 'text/html\r\nx: y',
      durationMs: 9,
    );
    expect(a.isStaged, isTrue);
    expect(a.fileName, 'passwd');
    expect(a.contentType, 'application/octet-stream');
    expect(a.durationMs, isNull); // files have no length
    final long = AttachmentService.cleanFileName(
      '${'x' * 300}.pdf',
      AttachmentKind.file,
    );
    expect(long, hasLength(200));
    expect(long, endsWith('.pdf'));
  });

  test('voice must be audio; its type comes from the bytes', () async {
    final v = await service.upload(
      ada,
      1,
      bytes: webm,
      kind: AttachmentKind.voice,
      contentType: 'text/html',
      durationMs: 1500,
    );
    expect(v.contentType, 'audio/webm');
    expect(v.durationMs, 1500);
    expect(
      () =>
          service.upload(ada, 1, bytes: [1, 2, 3], kind: AttachmentKind.voice),
      invalid('file'),
    );
    expect(
      () => service.upload(ada, 1, bytes: [], kind: AttachmentKind.file),
      invalid('file'),
    );
    expect(
      sniffAudio([...List.filled(4, 0), ...'ftypM4A'.codeUnits]),
      'audio/mp4',
    );
    expect(sniffAudio('OggS'.codeUnits), 'audio/ogg');
  });

  test('only my own staged uploads can be attached or discarded', () async {
    final a = await upload(ada);
    expect(() => service.staged(bob, [a.id]), invalid('attachmentIds'));
    expect(() => service.discard(bob, a.id), throwsA(isA<NotFoundException>()));
    await service.link(
      await service.staged(ada, [a.id]),
      AttachmentTarget.task,
      7,
    );
    // Attached: not staged any more.
    expect(() => service.staged(ada, [a.id]), invalid('attachmentIds'));
    expect(() => service.discard(ada, a.id), throwsA(isA<NotFoundException>()));

    final b = await upload(ada);
    await service.discard(ada, b.id);
    expect(storage.files, hasLength(1));
  });

  test('change checks every id before touching anything', () async {
    final old = await upload(ada);
    await service.link([old], AttachmentTarget.task, 7);
    final foreign = await upload(ada);
    await service.link([foreign], AttachmentTarget.task, 8);
    final fresh = await upload(ada);

    await expectLater(
      service.change(
        ada,
        AttachmentTarget.task,
        7,
        add: [fresh.id],
        remove: [foreign.id],
      ),
      invalid('removeAttachmentIds'),
    );
    expect(repo.rows[fresh.id]!.isStaged, isTrue);

    await service.change(
      ada,
      AttachmentTarget.task,
      7,
      add: [fresh.id],
      remove: [old.id],
    );
    final of = await service.of(AttachmentTarget.task, [7, 8, 9]);
    expect(of[7]!.map((a) => a.id), [fresh.id]);
    expect(of[8]!.map((a) => a.id), [foreign.id]);
    expect(of.containsKey(9), isFalse);
    expect(storage.files.containsKey(old.storageKey), isFalse);
    // Another target's id is not enough to read it.
    expect(
      () => service.content(AttachmentTarget.task, 7, foreign.id),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('forgotten staged uploads are swept, attached ones stay', () async {
    final forgotten = await upload(ada);
    final kept = await upload(ada);
    await service.link([kept], AttachmentTarget.project, 1);
    now = now.add(const Duration(days: 2));
    await upload(bob);
    expect(repo.rows.containsKey(forgotten.id), isFalse);
    expect(storage.files.containsKey(forgotten.storageKey), isFalse);
    expect(repo.rows.containsKey(kept.id), isTrue);
  });
}
