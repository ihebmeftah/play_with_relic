import 'package:freezed_annotation/freezed_annotation.dart';

import 'permission.dart';

part 'user.freezed.dart';

/// Domain entity: a user account (`users` table), owned by one admin.
/// Immutable, value-equality, `copyWith` from freezed. No JSON, no storage
/// concerns. The password hash is deliberately *not* part of the entity, so
/// it can never leak into a response by accident.
@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String name,
    required String email,
    required int adminId,

    /// Optional department (owned by the same admin).
    int? departmentId,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// `false` = deactivated: can't sign in, every session ended.
    @Default(true) bool isActive,

    /// Last time the user was connected (realtime). `null` = never.
    DateTime? lastSeenAt,

    /// Profile photo file name in the avatar storage. `null` = none.
    String? avatar,

    /// What this user may do in the workspace (see [Permission]).
    @Default(Permission.defaults) Set<Permission> permissions,
  }) = _User;
}
