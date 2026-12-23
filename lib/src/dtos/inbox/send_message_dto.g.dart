// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SendMessageDto _$SendMessageDtoFromJson(Map<String, dynamic> json) =>
    _SendMessageDto(
      body: json['body'] as String? ?? '',
      attachmentIds:
          (json['attachmentIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
    );

Map<String, dynamic> _$SendMessageDtoToJson(_SendMessageDto instance) =>
    <String, dynamic>{
      'body': instance.body,
      'attachmentIds': instance.attachmentIds,
    };
