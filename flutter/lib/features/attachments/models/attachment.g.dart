// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Attachment _$AttachmentFromJson(Map<String, dynamic> json) => Attachment(
  id: (json['id'] as num).toInt(),
  kind: $enumDecode(
    _$AttachmentKindEnumMap,
    json['kind'],
    unknownValue: AttachmentKind.file,
  ),
  fileName: json['fileName'] as String,
  contentType: json['contentType'] as String,
  size: (json['size'] as num).toInt(),
  durationMs: (json['durationMs'] as num?)?.toInt(),
  url: json['url'] as String?,
);

const _$AttachmentKindEnumMap = {
  AttachmentKind.file: 'file',
  AttachmentKind.voice: 'voice',
};
