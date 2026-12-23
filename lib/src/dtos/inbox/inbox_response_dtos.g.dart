// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_response_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccountRefDto _$AccountRefDtoFromJson(Map<String, dynamic> json) =>
    _AccountRefDto(
      role: $enumDecode(_$RoleEnumMap, json['role']),
      id: (json['id'] as num).toInt(),
    );

Map<String, dynamic> _$AccountRefDtoToJson(_AccountRefDto instance) =>
    <String, dynamic>{'role': _$RoleEnumMap[instance.role]!, 'id': instance.id};

const _$RoleEnumMap = {Role.user: 'user', Role.admin: 'admin'};

_MessageResponseDto _$MessageResponseDtoFromJson(Map<String, dynamic> json) =>
    _MessageResponseDto(
      id: (json['id'] as num).toInt(),
      sender: AccountRefDto.fromJson(json['sender'] as Map<String, dynamic>),
      recipient: AccountRefDto.fromJson(
        json['recipient'] as Map<String, dynamic>,
      ),
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map(
                (e) =>
                    AttachmentResponseDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <AttachmentResponseDto>[],
    );

Map<String, dynamic> _$MessageResponseDtoToJson(_MessageResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sender': instance.sender.toJson(),
      'recipient': instance.recipient.toJson(),
      'body': instance.body,
      'createdAt': instance.createdAt.toIso8601String(),
      'readAt': instance.readAt?.toIso8601String(),
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'attachments': instance.attachments.map((e) => e.toJson()).toList(),
    };

_ContactDto _$ContactDtoFromJson(Map<String, dynamic> json) => _ContactDto(
  role: $enumDecode(_$RoleEnumMap, json['role']),
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  online: json['online'] as bool? ?? false,
  lastSeenAt: json['lastSeenAt'] == null
      ? null
      : DateTime.parse(json['lastSeenAt'] as String),
  isActive: json['isActive'] as bool? ?? true,
  canMessage: json['canMessage'] as bool? ?? true,
  avatarUrl: json['avatarUrl'] as String?,
);

Map<String, dynamic> _$ContactDtoToJson(_ContactDto instance) =>
    <String, dynamic>{
      'role': _$RoleEnumMap[instance.role]!,
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'online': instance.online,
      'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
      'isActive': instance.isActive,
      'canMessage': instance.canMessage,
      'avatarUrl': instance.avatarUrl,
    };

_ConversationResponseDto _$ConversationResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ConversationResponseDto(
  contact: ContactDto.fromJson(json['contact'] as Map<String, dynamic>),
  lastMessage: json['lastMessage'] == null
      ? null
      : MessageResponseDto.fromJson(
          json['lastMessage'] as Map<String, dynamic>,
        ),
  unreadCount: (json['unreadCount'] as num).toInt(),
);

Map<String, dynamic> _$ConversationResponseDtoToJson(
  _ConversationResponseDto instance,
) => <String, dynamic>{
  'contact': instance.contact.toJson(),
  'lastMessage': instance.lastMessage?.toJson(),
  'unreadCount': instance.unreadCount,
};
