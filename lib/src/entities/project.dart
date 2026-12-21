import 'package:freezed_annotation/freezed_annotation.dart';

import 'project_enums.dart';

part 'project.freezed.dart';

/// Domain entity: a project (`projects` table), owned by one admin.
/// [startDate] / [dueDate] are calendar days (UTC midnight).
@freezed
abstract class Project with _$Project {
  const factory Project({
    required int id,
    required String name,
    String? description,
    required ProjectStatus status,
    required ProjectPriority priority,
    DateTime? startDate,
    DateTime? dueDate,
    int? departmentId,
    int? leadId,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Project;
}
