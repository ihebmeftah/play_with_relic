import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/core/media/media.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/attachments/models/attachment.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';
import 'auth_flow_test.dart' show enter;

const ada = AccountRef(role: UserRole.user, id: 5);

Future<void> go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
      .read(appRouterProvider)
      .go(location);
  await settle(tester);
}

Finder byKey(String key) => find.byKey(ValueKey(key));

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(byKey(key));
  await tester.tap(byKey(key));
  await settle(tester);
}

void main() {
  group('forms', () {
    testWidgets('new project: picked files are uploaded and attached; '
        'refused ones are reported', (tester) async {
      final projects = FakeProjectsRepository();
      final attachments = FakeAttachmentsRepository();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        projects: projects,
        attachments: attachments,
        files: FakeAttachmentPicker([
          draftFile('brief.pdf'),
          draftFile('movie.mp4', size: DraftFile.maxBytes + 1),
        ]),
      );
      await go(tester, '/projects');
      await tester.tap(find.text('New project').first);
      await settle(tester);
      expect(byKey('record-voice'), findsNothing); // files only
      await enter(tester, 'Name', 'Apollo');
      await tapKey(tester, 'attach-files');
      expect(find.text('brief.pdf'), findsOneWidget);
      expect(find.text('movie.mp4 is over 25 MB.'), findsOneWidget);
      expect(attachments.uploaded, isEmpty); // nothing sent before saving

      await tester.tap(find.text('Create project'));
      await settle(tester);
      expect(projects.created.single.attachmentIds, [501]);
      await drainToasts(tester);
    });

    testWidgets('edit task: record a voice note, remove a file, retry after '
        'a failed upload', (tester) async {
      final tasks = FakeTasksRepository(
        tasks: [
          task(1, title: 'Design', attachments: [attachment(9)]),
        ],
      );
      final attachments = FakeAttachmentsRepository();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        tasks: tasks,
        attachments: attachments,
      );
      await go(tester, '/tasks');
      await tester.tap(find.text('Design'));
      await settle(tester);

      await tapKey(tester, 'record-voice');
      expect(find.textContaining('Recording 0:'), findsOneWidget);
      // Saving now would lose the recording.
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(tasks.updated, isEmpty);
      await tapKey(tester, 'finish-recording');
      expect(byKey('play-draft'), findsOneWidget);
      expect(find.text('0:03'), findsOneWidget);

      final remove = find.descendant(
        of: byKey('attachment-9'),
        matching: find.bySemanticsLabel('Remove'),
      );
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await settle(tester);
      expect(byKey('attachment-9'), findsNothing);

      attachments.failNext = const ApiException(
        kind: ApiErrorKind.network,
        message: 'offline',
      );
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(tasks.updated, isEmpty);
      expect(byKey('play-draft'), findsOneWidget); // still there

      await tester.tap(find.text('Save'));
      await settle(tester);
      final (id, request) = tasks.updated.single;
      expect(id, 1);
      expect(request.addAttachmentIds, [501]);
      expect(request.removeAttachmentIds, [9]);
      expect(attachments.uploaded.single.isVoice, isTrue);
      await drainToasts(tester);
    });

    testWidgets('microphone refused: a toast, the form goes on', (
      tester,
    ) async {
      final recorder = FakeVoiceRecorder()
        ..error = const VoiceRecorderException('Allow microphone access.');
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        recorder: recorder,
      );
      await go(tester, '/tasks');
      await tester.tap(find.text('New task').first);
      await settle(tester);
      await tapKey(tester, 'record-voice');
      expect(find.text('Allow microphone access.'), findsOneWidget);
      expect(byKey('record-voice'), findsOneWidget);
      await drainToasts(tester);
    });

    testWidgets('a member who cannot edit still reaches the files', (
      tester,
    ) async {
      final player = FakeClipPlayer();
      final saver = FakeFileSaver();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: memberUser()),
        tasks: FakeTasksRepository(
          tasks: [
            task(
              1,
              title: 'Design',
              attachments: [
                attachment(8, kind: AttachmentKind.voice, durationMs: 4000),
                attachment(9),
              ],
            ),
          ],
        ),
        player: player,
        saver: saver,
        size: const Size(390, 844),
      );
      await go(tester, '/tasks');
      await tester.ensureVisible(find.text('Design'));
      await tester.tap(find.text('Design'));
      await settle(tester);
      expect(find.text('Task details'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      expect(byKey('attach-files'), findsNothing);
      expect(find.bySemanticsLabel('Remove'), findsNothing);

      await tapKey(tester, 'play-8');
      expect(player.played, hasLength(1));
      await tapKey(tester, 'play-8');
      expect(player.paused, isTrue);
      await tapKey(tester, 'download-9');
      expect(saver.saved, ['file9.pdf']);
      expect(tester.takeException(), isNull);
    });
  });

  group('inbox', () {
    Future<(FakeInboxRepository, FakeInboxSocket)> open(
      WidgetTester tester, {
      FakeAttachmentPicker? files,
      Contact? person,
      Size size = const Size(1440, 900),
    }) async {
      final repo = FakeInboxRepository(
        contacts: [person ?? contact(5, name: 'Ada Lovelace')],
      );
      repo.threads[ada] = [
        repo.message(1, testMe, ada, 'My secret', seen: true),
        repo.message(2, ada, testMe, 'Her words'),
      ];
      final socket = FakeInboxSocket();
      await pumpApp(
        tester,
        auth: FakeAuthRepository(restored: testUser),
        inbox: repo,
        socket: socket,
        files: files,
        size: size,
      );
      await go(tester, '/inbox?contact=user:5');
      return (repo, socket);
    }

    testWidgets('send a voice message and a file without text (phone)', (
      tester,
    ) async {
      final (repo, _) = await open(
        tester,
        files: FakeAttachmentPicker([draftFile('a.pdf')]),
        size: const Size(390, 844),
      );
      await tapKey(tester, 'record-voice');
      expect(byKey('message-input'), findsNothing);
      await tapKey(tester, 'finish-recording');
      await tapKey(tester, 'attach-files');
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'send-message');
      expect(repo.sent.single, (ada, ''));
      expect(repo.sentFiles.single, [501, 502]);
      expect(byKey('play-draft'), findsNothing); // composer cleared
      expect(byKey('download-501'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('delete my message: confirmed, then a marker', (tester) async {
      final (repo, _) = await open(tester);
      expect(byKey('delete-message-2'), findsNothing); // not mine
      await tapKey(tester, 'delete-message-1');
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(repo.deleted, isEmpty);

      await tapKey(tester, 'delete-message-1');
      await tester.tap(find.text('Delete'));
      await settle(tester);
      expect(repo.deleted, [1]);
      expect(find.text('My secret'), findsNothing);
      expect(find.text('You deleted this message'), findsOneWidget);
      expect(byKey('delete-message-1'), findsNothing);
    });

    testWidgets('they delete an unseen message: marker, badge drops', (
      tester,
    ) async {
      final (repo, socket) = await open(tester);
      expect(find.text('Her words'), findsWidgets);
      final badge = byKey('nav-badge-Inbox');
      expect(badge, findsOneWidget);
      socket.emit(
        MessageDeleted(
          FakeInboxRepository.deletedMarker(
            repo.message(2, ada, testMe, 'Her words'),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('Her words'), findsNothing);
      expect(find.text('This message was deleted'), findsOneWidget);
      expect(find.text('Message deleted'), findsOneWidget); // list preview
      expect(badge, findsNothing);
    });

    testWidgets('a contact without inbox access: presence and history, no '
        'composer', (tester) async {
      await open(
        tester,
        person: contact(
          5,
          name: 'Ada Lovelace',
          online: true,
          canMessage: false,
        ),
      );
      expect(
        find.descendant(
          of: byKey('thread-presence'),
          matching: find.text('Online'),
        ),
        findsOneWidget,
      );
      expect(find.text('Her words'), findsWidgets);
      expect(byKey('message-input'), findsNothing);
      expect(find.textContaining('no access to the inbox'), findsOneWidget);
    });
  });

  testWidgets('without inbox access the realtime socket still opens, and '
      'team presence is live', (tester) async {
    final socket = FakeInboxSocket();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(
        restored: memberUser(permissions: ['users.view']),
      ),
      socket: socket,
      team: FakeTeamRepository(members: [member(3, name: 'Cy')]),
    );
    expect(socket.starts, 1);
    await go(tester, '/team');
    socket.emit(
      const PresenceUpdate(
        account: AccountRef(role: UserRole.user, id: 3),
        online: true,
      ),
    );
    await settle(tester);
    expect(
      find.descendant(of: byKey('presence-3'), matching: find.text('Online')),
      findsOneWidget,
    );
  });
}
