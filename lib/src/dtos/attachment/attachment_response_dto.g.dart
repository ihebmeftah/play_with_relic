// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttachmentResponseDto _$AttachmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AttachmentResponseDto(
  id: (json['id'] as num).toInt(),
  kind: $enumDecode(_$AttachmentKindEnumMap, json['kind']),
  fileName: json['fileName'] as String,
  contentType: json['contentType'] as String,
  size: (json['size'] as num).toInt(),
  durationMs: (json['durationMs'] as num?)?.toInt(),
  url: json['url'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$AttachmentResponseDtoToJson(
  _AttachmentResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$AttachmentKindEnumMap[instance.kind]!,
  'fileName': instance.fileName,
  'contentType': instance.contentType,
  'size': instance.size,
  'durationMs': instance.durationMs,
  'url': instance.url,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$AttachmentKindEnumMap = {
  AttachmentKind.file: 'file',
  AttachmentKind.voice: 'voice',
};
