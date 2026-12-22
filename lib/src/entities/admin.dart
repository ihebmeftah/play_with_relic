import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin.freezed.dart';

/// Domain entity: an admin account (`admins` table). Owns [User]s.
/// The password hash is deliberately *not* part of the entity.
@freezed
abstract class Admin with _$Admin {
  const factory Admin({
    required int id,
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// Profile photo file name in the avatar storage. `null` = none.
    String? avatar,
  }) = _Admin;
}
