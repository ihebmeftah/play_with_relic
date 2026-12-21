import 'package:freezed_annotation/freezed_annotation.dart';

part 'department.freezed.dart';

/// Domain entity: a department (`departments` table), owned by one admin.
/// Users may belong to one department of the same admin.
@freezed
abstract class Department with _$Department {
  const factory Department({
    required int id,
    required String name,
    String? description,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Department;
}
