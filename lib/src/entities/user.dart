import 'package:freezed_annotation/freezed_annotation.dart';

import 'role.dart';

part 'user.freezed.dart';

/// Domain entity: the core business object. Immutable, value-equality,
/// `copyWith` from freezed. No JSON, no storage concerns.
/// The password hash is deliberately *not* part of the entity, so it can
/// never leak into a response by accident.
@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String name,
    required String email,
    required Role role,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _User;
}
