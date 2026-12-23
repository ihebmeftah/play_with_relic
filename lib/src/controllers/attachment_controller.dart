import 'dart:typed_data';

import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../dtos/attachment/attachment_response_dto.dart';
import '../entities/attachment.dart';
import '../middleware/authenticate.dart';
import '../middleware/require_permission.dart';
import '../services/attachment_service.dart';

const _file = FormFile('file');
const _kind = StringFormField('kind');
const _durationMs = IntFormField('durationMs');

/// Upload limits: one file of at most [AttachmentService.maxBytes].
const _limits = FormLimits(
  maxBodySize: AttachmentService.maxBytes + 64 * 1024,
  maxFileSize: AttachmentService.maxBytes,
  maxTotalFileSize: AttachmentService.maxBytes,
  maxFileCount: 1,
  maxFieldCount: 4,
  maxPartCount: 5,
);

/// HTTP layer for staged uploads. Downloads belong to the project, task or
/// message controllers, which know who may read them.
class AttachmentController {
  AttachmentController(this._service);

  final AttachmentService _service;

  /// POST /api/v1/attachments — `multipart/form-data`: `file`, `kind`
  /// (`file` by default, or `voice`), `durationMs` (voice).
  Future<Response> upload(Request req) async {
    final form = await req.multipartForm(limits: _limits);
    try {
      final rawKind = form.fields(_kind) ?? AttachmentKind.file.name;
      final kind = AttachmentKind.values
          .where((k) => k.name == rawKind)
          .firstOrNull;
      if (kind == null) {
        throw const ValidationException({
          'kind': 'Must be one of: file, voice',
        });
      }
      final file = form.files.get(_file);
      final bytes = await file.read().fold(
        BytesBuilder(copy: false),
        (b, chunk) => b..add(chunk),
      );
      final type = file.bodyType?.mimeType;
      final attachment = await _service.upload(
        req.account.ref,
        req.orgId,
        bytes: bytes.takeBytes(),
        kind: kind,
        fileName: file.filename,
        contentType: type == null
            ? null
            : '${type.primaryType}/${type.subType}',
        durationMs: form.fields(_durationMs),
      );
      return JsonResponse.created({
        'data': AttachmentResponseDto.fromEntity(attachment).toJson(),
      });
    } finally {
      await form.dispose();
    }
  }

  /// DELETE /api/v1/attachments/:id — one of the caller's staged uploads.
  Future<Response> discard(Request req) async {
    await _service.discard(req.account.ref, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }
}
