import 'package:json_annotation/json_annotation.dart';

import '../../attachments/models/attachment.dart';

part 'project.g.dart';

/// Lifecycle of a project (API `status`). [unknown] = a value this client
/// doesn't know yet.
enum ProjectStatus {
  planning('Planning'),
  active('Active'),
  onHold('On hold'),
  completed('Completed'),
  cancelled('Cancelled'),
  unknown('Unknown');

  const ProjectStatus(this.label);
  final String label;

  /// The values the API accepts (everything but [unknown]).
  static List<ProjectStatus> get selectable =>
      values.where((s) => s != unknown).toList();
}

/// How urgent a project is (API `priority`).
enum ProjectPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  urgent('Urgent'),
  unknown('Unknown');

  const ProjectPriority(this.label);
  final String label;

  static List<ProjectPriority> get selectable =>
      values.where((p) => p != unknown).toList();
}

/// `{id, name}` of the project's department.
@JsonSerializable(createToJson: false)
class ProjectDepartment {
  const ProjectDepartment({required this.id, required this.name});

  factory ProjectDepartment.fromJson(Map<String, dynamic> json) =>
      _$ProjectDepartmentFromJson(json);

  final int id;
  final String name;
}

/// `{id, name, email}` of the project lead (one of the admin's users).
@JsonSerializable(createToJson: false)
class ProjectLead {
  const ProjectLead({
    required this.id,
    required this.name,
    required this.email,
  });

  factory ProjectLead.fromJson(Map<String, dynamic> json) =>
      _$ProjectLeadFromJson(json);

  final int id;
  final String name;
  final String email;
}

/// A project (`/api/v1/projects`). [startDate] / [dueDate] are calendar
/// days (`YYYY-MM-DD`), parsed as local midnight.
@JsonSerializable(createToJson: false)
class Project {
  const Project({
    required this.id,
    required this.name,
    this.description,
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
    this.department,
    this.lead,
    required this.createdAt,
    this.updatedAt,
    this.attachments = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  final int id;
  final String name;
  final String? description;
  @JsonKey(unknownEnumValue: ProjectStatus.unknown)
  final ProjectStatus status;
  @JsonKey(unknownEnumValue: ProjectPriority.unknown)
  final ProjectPriority priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final ProjectDepartment? department;
  final ProjectLead? lead;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Its files, in the order they were added.
  @JsonKey(defaultValue: <Attachment>[])
  final List<Attachment> attachments;

  bool get isClosed =>
      status == ProjectStatus.completed || status == ProjectStatus.cancelled;

  /// Due before [today] and still open.
  bool isOverdue(DateTime today) {
    final due = dueDate;
    if (due == null || isClosed) return false;
    return due.isBefore(DateTime(today.year, today.month, today.day));
  }
}
