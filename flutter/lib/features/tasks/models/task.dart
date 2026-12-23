import 'package:json_annotation/json_annotation.dart';

import '../../attachments/models/attachment.dart';

part 'task.g.dart';

/// Board column of a task (API `status`), in board order. [unknown] = a
/// value this client doesn't know yet (shown in no column).
enum TaskStatus {
  todo('To do'),
  inProgress('In progress'),
  inReview('In review'),
  done('Done'),
  unknown('Unknown');

  const TaskStatus(this.label);
  final String label;

  /// The board columns (everything but [unknown]).
  static List<TaskStatus> get columns =>
      values.where((s) => s != unknown).toList();
}

/// How urgent a task is (API `priority`).
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  urgent('Urgent'),
  unknown('Unknown');

  const TaskPriority(this.label);
  final String label;

  static List<TaskPriority> get selectable =>
      values.where((p) => p != unknown).toList();
}

/// `{id, name}` of the task's project.
@JsonSerializable(createToJson: false)
class TaskProject {
  const TaskProject({required this.id, required this.name});

  factory TaskProject.fromJson(Map<String, dynamic> json) =>
      _$TaskProjectFromJson(json);

  final int id;
  final String name;
}

/// `{id, name, email}` of the assignee (one of the admin's users).
@JsonSerializable(createToJson: false)
class TaskAssignee {
  const TaskAssignee({
    required this.id,
    required this.name,
    required this.email,
  });

  factory TaskAssignee.fromJson(Map<String, dynamic> json) =>
      _$TaskAssigneeFromJson(json);

  final int id;
  final String name;
  final String email;
}

/// A task (`/api/v1/tasks`). [project] `null` = standalone task. [dueDate]
/// is a calendar day (`YYYY-MM-DD`), parsed as local midnight.
@JsonSerializable(createToJson: false)
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.dueDate,
    this.project,
    this.assignee,
    required this.createdAt,
    this.updatedAt,
    this.attachments = const [],
  });

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

  final int id;
  final String title;
  final String? description;
  @JsonKey(unknownEnumValue: TaskStatus.unknown)
  final TaskStatus status;
  @JsonKey(unknownEnumValue: TaskPriority.unknown)
  final TaskPriority priority;
  final DateTime? dueDate;
  final TaskProject? project;
  final TaskAssignee? assignee;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Its files and voice notes, in the order they were added.
  @JsonKey(defaultValue: <Attachment>[])
  final List<Attachment> attachments;

  /// The same task in another column (optimistic board move).
  Task withStatus(TaskStatus status) => Task(
    id: id,
    title: title,
    description: description,
    status: status,
    priority: priority,
    dueDate: dueDate,
    project: project,
    assignee: assignee,
    createdAt: createdAt,
    updatedAt: updatedAt,
    attachments: attachments,
  );

  /// Due before [today] and not done.
  bool isOverdue(DateTime today) {
    final due = dueDate;
    if (due == null || status == TaskStatus.done) return false;
    return due.isBefore(DateTime(today.year, today.month, today.day));
  }
}
