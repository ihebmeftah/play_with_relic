import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';

import '../../../core/media/media.dart';

part 'attachment.g.dart';

/// A file, or a voice recording (played instead of downloaded).
enum AttachmentKind { file, voice }

/// A file on a project, task or message. [url] is its download path on the
/// API (needs the token; `null` until it is attached to something).
@JsonSerializable(createToJson: false)
class Attachment {
  const Attachment({
    required this.id,
    required this.kind,
    required this.fileName,
    required this.contentType,
    required this.size,
    this.durationMs,
    this.url,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) =>
      _$AttachmentFromJson(json);

  final int id;
  @JsonKey(unknownEnumValue: AttachmentKind.file)
  final AttachmentKind kind;
  final String fileName;
  final String contentType;

  /// Bytes.
  final int size;
  final int? durationMs;
  final String? url;

  bool get isVoice => kind == AttachmentKind.voice;

  Duration? get duration =>
      durationMs == null ? null : Duration(milliseconds: durationMs!);
}

/// A file picked or recorded here, not saved yet. It is uploaded when the
/// form is saved or the message sent; [uploadedId] then remembers it, so a
/// retry after an error doesn't upload it again.
class DraftFile {
  DraftFile({
    required this.name,
    required this.bytes,
    required this.contentType,
    this.kind = AttachmentKind.file,
    this.duration,
    int? size,
  }) : size = size ?? bytes.length;

  factory DraftFile.voice(VoiceRecording r) => DraftFile(
    name: 'voice.${r.mimeType.split('/').last}',
    bytes: r.bytes,
    contentType: r.mimeType,
    kind: AttachmentKind.voice,
    duration: r.duration,
  );

  final String name;

  /// The content; left empty for a file over [maxBytes] (never read).
  final Uint8List bytes;
  final String contentType;
  final AttachmentKind kind;
  final Duration? duration;
  final int size;
  int? uploadedId;

  /// Same limits as the API.
  static const maxBytes = 25 * 1024 * 1024;
  static const maxCount = 20;

  bool get isVoice => kind == AttachmentKind.voice;

  /// Why the API would refuse it, or `null`.
  String? get problem {
    if (size > maxBytes) return '$name is over 25 MB.';
    if (bytes.isEmpty) return '$name is empty.';
    return null;
  }

  static const _types = {
    'pdf': 'application/pdf',
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'gif': 'image/gif',
    'webp': 'image/webp',
    'svg': 'image/svg+xml',
    'txt': 'text/plain',
    'csv': 'text/csv',
    'zip': 'application/zip',
    'mp3': 'audio/mpeg',
    'mp4': 'video/mp4',
    'doc': 'application/msword',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  };

  /// Content type from the extension of [name].
  static String typeOf(String name) =>
      _types[name.split('.').last.toLowerCase()] ?? 'application/octet-stream';
}
