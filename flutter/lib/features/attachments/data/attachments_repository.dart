import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../models/attachment.dart';
import 'attachments_api.dart';

/// File transfers over [AttachmentsApi]. Throws only [ApiException].
class AttachmentsRepository {
  AttachmentsRepository(this._api);

  final AttachmentsApi _api;

  /// Uploads those of [files] not uploaded yet, one by one, and returns the
  /// ids of all of them, in order.
  Future<List<int>> uploadAll(List<DraftFile> files) async => [
    for (final f in files) f.uploadedId ??= await _upload(f),
  ];

  Future<int> _upload(DraftFile f) => _guard(
    () async => (await _api.upload(
      MultipartFile.fromBytes(
        f.bytes,
        filename: f.name,
        contentType: DioMediaType.parse(f.contentType),
      ),
      kind: f.kind.name,
      durationMs: f.duration?.inMilliseconds,
    )).data.id,
  );

  Future<Uint8List> download(Attachment attachment) => _guard(() async {
    final bytes = await _api.download(attachment.url!);
    return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
