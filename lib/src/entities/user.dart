import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// Domain entity: the core business object. Immutable, value-equality,
/// `copyWith` from freezed. No JSON, no storage concerns.
@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _User;
}
