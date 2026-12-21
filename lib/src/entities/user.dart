import 'package:freezed_annotation/freezed_annotation.dart';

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
  }) = _User;
}
