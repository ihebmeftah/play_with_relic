import '../auth/avatar_url.dart';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/account.dart';
import '../../entities/account_ref.dart';
import '../../entities/message.dart';
import '../../entities/role.dart';

part 'inbox_response_dtos.freezed.dart';
part 'inbox_response_dtos.g.dart';

/// `{role, id}`: one account (ids repeat across roles).
@freezed
abstract class AccountRefDto with _$AccountRefDto {
  const factory AccountRefDto({required Role role, required int id}) =
      _AccountRefDto;

  factory AccountRefDto.fromJson(Map<String, dynamic> json) =>
      _$AccountRefDtoFromJson(json);

  factory AccountRefDto.fromEntity(AccountRef r) =>
      AccountRefDto(role: r.role, id: r.id);
}

/// A message. `readAt` `null` = not seen yet by the recipient.
@freezed
abstract class MessageResponseDto with _$MessageResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory MessageResponseDto({
    required int id,
    required AccountRefDto sender,
    required AccountRefDto recipient,
    required String body,
    required DateTime createdAt,
    DateTime? readAt,
  }) = _MessageResponseDto;

  factory MessageResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MessageResponseDtoFromJson(json);

  factory MessageResponseDto.fromEntity(Message m) => MessageResponseDto(
    id: m.id,
    sender: AccountRefDto.fromEntity(m.sender),
    recipient: AccountRefDto.fromEntity(m.recipient),
    body: m.body,
    createdAt: m.createdAt.toUtc(),
    readAt: m.readAt?.toUtc(),
  );
}

/// Someone the caller can message, with their presence. `lastSeenAt` is
/// only recorded for users; `isActive` is `false` for a deactivated user
/// (can't be messaged).
@freezed
abstract class ContactDto with _$ContactDto {
  const factory ContactDto({
    required Role role,
    required int id,
    required String name,
    required String email,
    @Default(false) bool online,
    DateTime? lastSeenAt,
    @Default(true) bool isActive,

    /// Profile photo, relative to the API base (`/api/v1/avatars/...`).
    String? avatarUrl,
  }) = _ContactDto;

  factory ContactDto.fromJson(Map<String, dynamic> json) =>
      _$ContactDtoFromJson(json);

  factory ContactDto.fromAccount(Account a, {bool online = false}) =>
      ContactDto(
        role: a.role,
        id: a.id,
        name: a.name,
        email: a.email,
        online: online,
        lastSeenAt: switch (a) {
          UserAccount(:final user) => user.lastSeenAt?.toUtc(),
          AdminAccount() => null,
        },
        isActive: switch (a) {
          UserAccount(:final user) => user.isActive,
          AdminAccount() => true,
        },
        avatarUrl: avatarUrlOf(a.avatar),
      );
}

/// One row of the inbox: a contact, the last message exchanged (if any)
/// and how many of their messages the caller hasn't seen.
@freezed
abstract class ConversationResponseDto with _$ConversationResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory ConversationResponseDto({
    required ContactDto contact,
    MessageResponseDto? lastMessage,
    required int unreadCount,
  }) = _ConversationResponseDto;

  factory ConversationResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ConversationResponseDtoFromJson(json);
}
