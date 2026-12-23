import '../../projects/models/project_requests.dart'
    show formatApiDate, noneSelected;
import 'task.dart';

// Request bodies for the task endpoints. Hand-written `toJson` because
// nullable fields must be sent as `null` to clear them on edit.

/// Which tasks a board shows (`GET /api/v1/tasks` filters). Value-equal so
/// it can key the `taskBoardProvider` family.
class TaskFilter {
  const TaskFilter({this.projectId, this.withoutProject = false, this.search});

  /// Only this project's tasks.
  final int? projectId;

  /// Only standalone tasks (ignored when [projectId] is set).
  final bool withoutProject;
  final String? search;

  @override
  bool operator ==(Object other) =>
      other is TaskFilter &&
      other.projectId == projectId &&
      other.withoutProject == withoutProject &&
      other.search == search;

  @override
  int get hashCode => Object.hash(projectId, withoutProject, search);
}

/// Body of `POST /api/v1/tasks` and `PATCH /api/v1/tasks/:id`. All fields
/// are always sent, so on edit a cleared field becomes `null`.
class TaskRequest {
  const TaskRequest({
    required this.title,
    this.description,
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.projectId,
    this.assigneeId,
    this.attachmentIds = const [],
    this.addAttachmentIds = const [],
    this.removeAttachmentIds = const [],
  });

  /// From `ShadFormState.value` (ids = API keys; `dueDate` is `DateTime?`,
  /// selects use [noneSelected] for none).
  factory TaskRequest.fromForm(Map<String, dynamic> form) {
    final description = (form['description'] as String? ?? '').trim();
    int? ref(Object? v) => (v is int && v != noneSelected) ? v : null;
    return TaskRequest(
      title: (form['title'] as String? ?? '').trim(),
      description: description.isEmpty ? null : description,
      status: form['status'] as TaskStatus? ?? TaskStatus.todo,
      priority: form['priority'] as TaskPriority? ?? TaskPriority.medium,
      dueDate: form['dueDate'] as DateTime?,
      projectId: ref(form['projectId']),
      assigneeId: ref(form['assigneeId']),
    );
  }

  final String title;
  final String? description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime? dueDate;
  final int? projectId;
  final int? assigneeId;

  /// Create only: uploaded files to attach.
  final List<int> attachmentIds;

  /// Edit only: uploaded files to attach, and attachments to delete.
  final List<int> addAttachmentIds;
  final List<int> removeAttachmentIds;

  /// The same request with files: [create] for a new task, [add] / [remove]
  /// for an edit.
  TaskRequest withFiles({
    List<int> create = const [],
    List<int> add = const [],
    List<int> remove = const [],
  }) => TaskRequest(
    title: title,
    description: description,
    status: status,
    priority: priority,
    dueDate: dueDate,
    projectId: projectId,
    assigneeId: assigneeId,
    attachmentIds: create,
    addAttachmentIds: add,
    removeAttachmentIds: remove,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'dueDate': dueDate == null ? null : formatApiDate(dueDate!),
    'projectId': projectId,
    'assigneeId': assigneeId,
    if (attachmentIds.isNotEmpty) 'attachmentIds': attachmentIds,
    if (addAttachmentIds.isNotEmpty) 'addAttachmentIds': addAttachmentIds,
    if (removeAttachmentIds.isNotEmpty)
      'removeAttachmentIds': removeAttachmentIds,
  };
}

/// Body of a board move: `PATCH /api/v1/tasks/:id` with `{status}` only.
class TaskMoveRequest {
  const TaskMoveRequest(this.status);

  final TaskStatus status;

  Map<String, dynamic> toJson() => {'status': status.name};
}
