import 'package:freezed_annotation/freezed_annotation.dart';

import 'task_enums.dart';

part 'task.freezed.dart';

/// Domain entity: a task (`tasks` table), owned by one admin. It belongs to
/// a project or stands alone ([projectId] `null`). [dueDate] is a calendar
/// day (UTC midnight).
@freezed
abstract class Task with _$Task {
  const factory Task({
    required int id,
    required String title,
    String? description,
    required TaskStatus status,
    required TaskPriority priority,
    DateTime? dueDate,
    int? projectId,
    int? assigneeId,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Task;
}
