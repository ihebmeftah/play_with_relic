import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/user.dart';

part 'user_response_dto.freezed.dart';
part 'user_response_dto.g.dart';

/// Output DTO: the public JSON shape of a [User] (camelCase, UTC dates),
/// as returned by `/api/v1/users`, plus live presence ([online]).
/// Never contains the password or its hash.
@freezed
abstract class UserResponseDto with _$UserResponseDto {
  const factory UserResponseDto({
    required int id,
    required String name,
    required String email,
    required int adminId,
    int? departmentId,
    required DateTime createdAt,
    DateTime? updatedAt,
    @Default(true) bool isActive,

    /// Last time the user was connected; `null` = never.
    DateTime? lastSeenAt,

    /// Connected right now (an open realtime socket).
    @Default(false) bool online,
  }) = _UserResponseDto;

  factory UserResponseDto.fromJson(Map<String, dynamic> json) =>
      _$UserResponseDtoFromJson(json);

  factory UserResponseDto.fromEntity(User user, {bool online = false}) =>
      UserResponseDto(
        id: user.id,
        name: user.name,
        email: user.email,
        adminId: user.adminId,
        departmentId: user.departmentId,
        createdAt: user.createdAt.toUtc(),
        updatedAt: user.updatedAt?.toUtc(),
        isActive: user.isActive,
        lastSeenAt: user.lastSeenAt?.toUtc(),
        online: online,
      );
}
