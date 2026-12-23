import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/attachment.dart';

part 'attachment_response_dto.freezed.dart';
part 'attachment_response_dto.g.dart';

/// Output DTO: a file or voice recording. `url` (relative to the API base,
/// needs the bearer token) downloads it; `null` while it is staged.
@freezed
abstract class AttachmentResponseDto with _$AttachmentResponseDto {
  const factory AttachmentResponseDto({
    required int id,
    required AttachmentKind kind,
    required String fileName,
    required String contentType,
    required int size,
    int? durationMs,
    String? url,
    required DateTime createdAt,
  }) = _AttachmentResponseDto;

  factory AttachmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AttachmentResponseDtoFromJson(json);

  factory AttachmentResponseDto.fromEntity(Attachment a) =>
      AttachmentResponseDto(
        id: a.id,
        kind: a.kind,
        fileName: a.fileName,
        contentType: a.contentType,
        size: a.size,
        durationMs: a.durationMs,
        url: switch (a) {
          Attachment(:final projectId?) =>
            '/api/v1/projects/$projectId/attachments/${a.id}',
          Attachment(:final taskId?) =>
            '/api/v1/tasks/$taskId/attachments/${a.id}',
          Attachment(:final messageId?) =>
            '/api/v1/inbox/messages/$messageId/attachments/${a.id}',
          _ => null,
        },
        createdAt: a.createdAt.toUtc(),
      );
}
