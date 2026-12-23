import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/utils/format.dart';
import 'package:taskflow/features/attachments/controllers/attachments_controllers.dart';
import 'package:taskflow/features/attachments/data/attachments_api.dart';
import 'package:taskflow/features/attachments/data/attachments_repository.dart';
import 'package:taskflow/features/attachments/models/attachment.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/tasks/models/task_requests.dart';

import '../support/fakes.dart';

/// Answers every request and keeps what was sent.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  late ResponseBody Function(RequestOptions r) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late AttachmentsRepository repo;

  ResponseBody json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      'content-type': ['application/json'],
    },
  );

  setUp(() {
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = server;
    repo = AttachmentsRepository(AttachmentsApi(dio));
  });

  test('uploads each file once, even when retried after an error', () async {
    var fail = true;
    server.answer = (r) {
      if (server.requests.length == 2 && fail) {
        fail = false;
        return json(422, {
          'error': {'status': 422, 'message': 'Validation failed'},
        });
      }
      return json(201, {
        'data': {
          'id': server.requests.length,
          'kind': 'voice',
          'fileName': 'v',
          'contentType': 'audio/webm',
          'size': 3,
        },
      });
    };
    final voice = DraftFile(
      name: 'voice.webm',
      bytes: Uint8List.fromList([1]),
      contentType: 'audio/webm',
      kind: AttachmentKind.voice,
      duration: const Duration(seconds: 2),
    );
    final files = [voice, draftFile('b.pdf')];
    await expectLater(repo.uploadAll(files), throwsA(isA<ApiException>()));
    expect(await repo.uploadAll(files), [1, 3]);
    expect(server.requests, hasLength(3));

    final form = server.requests.first.data as FormData;
    expect(Map.fromEntries(form.fields), {
      'kind': 'voice',
      'durationMs': '2000',
    });
    expect(form.files.single.value.filename, 'voice.webm');
    // A plain file has no duration field.
    final second = server.requests.last.data as FormData;
    expect(Map.fromEntries(second.fields), {'kind': 'file'});
  });

  test('downloads the bytes at the attachment url', () async {
    server.answer = (_) => ResponseBody.fromBytes([5, 6], 200);
    expect(await repo.download(attachment(4)), [5, 6]);
    expect(
      server.requests.single.uri.toString(),
      'http://api.test/api/v1/files/4',
    );
  });

  test('draft refuses files the API would refuse', () {
    final draft = AttachmentsDraft();
    addTearDown(draft.dispose);
    final problems = draft.addAll([
      draftFile('ok.pdf'),
      draftFile('huge.zip', size: DraftFile.maxBytes + 1),
    ]);
    expect(problems, ['huge.zip is over 25 MB.']);
    expect(draft.files.single.name, 'ok.pdf');
    expect(DraftFile.typeOf('A.PDF'), 'application/pdf');
    expect(DraftFile.typeOf('noext'), 'application/octet-stream');
  });

  test('request bodies only mention files when there are any', () {
    const task = TaskRequest(title: 'T');
    expect(task.toJson().keys, isNot(contains('addAttachmentIds')));
    final edited = task.withFiles(add: [1], remove: [2]).toJson();
    expect(edited['addAttachmentIds'], [1]);
    expect(edited['removeAttachmentIds'], [2]);
    expect(edited.containsKey('attachmentIds'), isFalse);
    expect(task.withFiles(create: [3]).toJson()['attachmentIds'], [3]);
  });

  test('messageDeleted frame and previews', () {
    final event = InboxEvent.tryParse({
      'type': 'messageDeleted',
      'data': {
        'id': 1,
        'sender': {'role': 'user', 'id': 5},
        'recipient': {'role': 'admin', 'id': 1},
        'body': '',
        'createdAt': '2026-01-01T00:00:00Z',
        'deletedAt': '2026-01-01T00:01:00Z',
        'attachments': <Object>[],
      },
    });
    expect(event, isA<MessageDeleted>());
    expect((event! as MessageDeleted).message.preview, 'Message deleted');
    expect(formatBytes(3 * 1024 * 1024), '3.0 MB');
    expect(formatClock(const Duration(seconds: 67)), '1:07');
  });
}
