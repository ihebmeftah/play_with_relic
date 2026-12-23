import 'project.dart';

// Request body for the project endpoints. Hand-written `toJson` because
// nullable fields must be sent as `null` to clear them on edit.

/// Select value for "none" (department / lead).
const noneSelected = 0;

/// Filters of `GET /api/v1/projects`; `null` = any.
class ProjectFilter {
  const ProjectFilter({this.status, this.priority, this.search});

  final ProjectStatus? status;
  final ProjectPriority? priority;
  final String? search;

  @override
  bool operator ==(Object other) =>
      other is ProjectFilter &&
      other.status == status &&
      other.priority == priority &&
      other.search == search;

  @override
  int get hashCode => Object.hash(status, priority, search);
}

/// `YYYY-MM-DD` of a calendar day.
String formatApiDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Body of `POST /api/v1/projects` and `PATCH /api/v1/projects/:id`. All
/// fields are always sent, so on edit a cleared field becomes `null`.
class ProjectRequest {
  const ProjectRequest({
    required this.name,
    this.description,
    this.status = ProjectStatus.planning,
    this.priority = ProjectPriority.medium,
    this.startDate,
    this.dueDate,
    this.departmentId,
    this.leadId,
    this.attachmentIds = const [],
    this.addAttachmentIds = const [],
    this.removeAttachmentIds = const [],
  });

  /// From `ShadFormState.value` (ids = API keys; dates are `DateTime?`,
  /// selects use [noneSelected] for none).
  factory ProjectRequest.fromForm(Map<String, dynamic> form) {
    final description = (form['description'] as String? ?? '').trim();
    int? ref(Object? v) => (v is int && v != noneSelected) ? v : null;
    return ProjectRequest(
      name: (form['name'] as String? ?? '').trim(),
      description: description.isEmpty ? null : description,
      status: form['status'] as ProjectStatus? ?? ProjectStatus.planning,
      priority: form['priority'] as ProjectPriority? ?? ProjectPriority.medium,
      startDate: form['startDate'] as DateTime?,
      dueDate: form['dueDate'] as DateTime?,
      departmentId: ref(form['departmentId']),
      leadId: ref(form['leadId']),
    );
  }

  final String name;
  final String? description;
  final ProjectStatus status;
  final ProjectPriority priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int? departmentId;
  final int? leadId;

  /// Create only: uploaded files to attach.
  final List<int> attachmentIds;

  /// Edit only: uploaded files to attach, and attachments to delete.
  final List<int> addAttachmentIds;
  final List<int> removeAttachmentIds;

  /// The same request with files: [create] for a new project, [add] / [remove]
  /// for an edit.
  ProjectRequest withFiles({
    List<int> create = const [],
    List<int> add = const [],
    List<int> remove = const [],
  }) => ProjectRequest(
    name: name,
    description: description,
    status: status,
    priority: priority,
    startDate: startDate,
    dueDate: dueDate,
    departmentId: departmentId,
    leadId: leadId,
    attachmentIds: create,
    addAttachmentIds: add,
    removeAttachmentIds: remove,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'startDate': startDate == null ? null : formatApiDate(startDate!),
    'dueDate': dueDate == null ? null : formatApiDate(dueDate!),
    'departmentId': departmentId,
    'leadId': leadId,
    if (attachmentIds.isNotEmpty) 'attachmentIds': attachmentIds,
    if (addAttachmentIds.isNotEmpty) 'addAttachmentIds': addAttachmentIds,
    if (removeAttachmentIds.isNotEmpty)
      'removeAttachmentIds': removeAttachmentIds,
  };
}
