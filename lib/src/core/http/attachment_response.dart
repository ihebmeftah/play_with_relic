import 'dart:typed_data';

import 'package:relic/relic.dart';

import '../../services/attachment_service.dart';

/// Sends an attachment as a download. Its type is the uploader's claim, so
/// browsers are told never to render it (`attachment`, `nosniff`,
/// sandboxed CSP).
Response attachmentResponse(AttachmentContent content) {
  final a = content.attachment;
  final [primary, sub] = a.contentType.split('/');
  final bytes = content.bytes;
  return Response.ok(
    body: Body.fromData(
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      mimeType: MimeType(primary, sub),
    ),
    headers: Headers.build((h) {
      h['content-disposition'] = [
        "attachment; filename*=UTF-8''${_rfc5987(a.fileName)}",
      ];
      h['cache-control'] = ['private, max-age=3600'];
      h['x-content-type-options'] = ['nosniff'];
      h['content-security-policy'] = ["default-src 'none'; sandbox"];
    }),
  );
}

/// Percent-encoding for `filename*`: also what `encodeComponent` leaves.
String _rfc5987(String name) => Uri.encodeComponent(name).replaceAllMapped(
  RegExp(r"['()*]"),
  (m) => '%${m[0]!.codeUnitAt(0).toRadixString(16).toUpperCase()}',
);
