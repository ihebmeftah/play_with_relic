import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';

part 'attachment.freezed.dart';

/// What an [Attachment] is: any file, or a voice recording.
enum AttachmentKind { file, voice }

/// What an attachment can belong to.
enum AttachmentTarget { project, task, message }

/// Domain entity: an uploaded file (`attachments` table). At most one of
/// [projectId] / [taskId] / [messageId] is set; none = "staged": uploaded
/// but not attached yet, usable only by its [uploader].
@freezed
abstract class Attachment with _$Attachment {
  const Attachment._();

  const factory Attachment({
    required int id,

    /// The workspace (owning admin).
    required int adminId,

    /// Who uploaded it; `null` once that account is deleted.
    AccountRef? uploader,
    int? projectId,
    int? taskId,
    int? messageId,
    required AttachmentKind kind,
    required String fileName,
    required String contentType,

    /// Bytes.
    required int size,

    /// Voice recordings: length measured by the client, if it sent one.
    int? durationMs,

    /// Its name in the attachment storage (never sent to clients).
    required String storageKey,
    required DateTime createdAt,
  }) = _Attachment;

  bool get isStaged => projectId == null && taskId == null && messageId == null;

  int? idOf(AttachmentTarget target) => switch (target) {
    AttachmentTarget.project => projectId,
    AttachmentTarget.task => taskId,
    AttachmentTarget.message => messageId,
  };
}
