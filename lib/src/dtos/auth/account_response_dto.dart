import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/account.dart';
import '../../entities/role.dart';

part 'account_response_dto.freezed.dart';
part 'account_response_dto.g.dart';

/// Output DTO for the signed-in account (login, register, `/auth/me`).
/// [role] is not stored: it says whether the account is in `admins` or
/// `users`. Never contains the password or its hash.
@freezed
abstract class AccountResponseDto with _$AccountResponseDto {
  const factory AccountResponseDto({
    required int id,
    required String name,
    required String email,
    required Role role,

    /// The owning admin; only present for users.
    // ignore: invalid_annotation_target
    @JsonKey(includeIfNull: false) int? adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _AccountResponseDto;

  factory AccountResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AccountResponseDtoFromJson(json);

  factory AccountResponseDto.fromAccount(Account account) => AccountResponseDto(
    id: account.id,
    name: account.name,
    email: account.email,
    role: account.role,
    adminId: switch (account) {
      UserAccount(:final user) => user.adminId,
      AdminAccount() => null,
    },
    createdAt: account.createdAt.toUtc(),
    updatedAt: account.updatedAt?.toUtc(),
  );
}
