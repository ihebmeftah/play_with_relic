// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountRef _$AccountRefFromJson(Map<String, dynamic> json) => AccountRef(
  role: $enumDecode(
    _$UserRoleEnumMap,
    json['role'],
    unknownValue: UserRole.unknown,
  ),
  id: (json['id'] as num).toInt(),
);

const _$UserRoleEnumMap = {
  UserRole.user: 'user',
  UserRole.admin: 'admin',
  UserRole.unknown: '__unknown__',
};

Contact _$ContactFromJson(Map<String, dynamic> json) => Contact(
  role: $enumDecode(
    _$UserRoleEnumMap,
    json['role'],
    unknownValue: UserRole.unknown,
  ),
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

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
  id: (json['id'] as num).toInt(),
  sender: AccountRef.fromJson(json['sender'] as Map<String, dynamic>),
  recipient: AccountRef.fromJson(json['recipient'] as Map<String, dynamic>),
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
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Conversation _$ConversationFromJson(Map<String, dynamic> json) => Conversation(
  contact: Contact.fromJson(json['contact'] as Map<String, dynamic>),
  lastMessage: json['lastMessage'] == null
      ? null
      : Message.fromJson(json['lastMessage'] as Map<String, dynamic>),
  unreadCount: (json['unreadCount'] as num).toInt(),
);

UnreadCount _$UnreadCountFromJson(Map<String, dynamic> json) =>
    UnreadCount(count: (json['count'] as num).toInt());
