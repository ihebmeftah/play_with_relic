import '../core/exceptions/app_exception.dart';
import '../dtos/project/project_schemas.dart';
import '../dtos/task/create_task_dto.dart';
import '../dtos/task/update_task_dto.dart';
import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../entities/project.dart';
import '../entities/task.dart';
import '../entities/user.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/user_repository.dart';
import 'attachment_service.dart';

/// A task with its project and assignee resolved (both optional) and its
/// files and voice recordings.
typedef TaskView = ({
  Task task,
  Project? project,
  User? assignee,
  List<Attachment> attachments,
});

/// Business logic for tasks. Scoped to the calling admin like projects:
/// another admin's task is 404, and the project / assignee must be one of
/// the caller's own (422). A task without a project is a standalone task.
/// Knows nothing about HTTP.
///
/// `visibleTo` (a user without `tasks.viewAll`) narrows every operation to
/// the tasks assigned to that user; others are 404. A task they create
/// without an assignee is assigned to them, so they keep seeing it.
class TaskService {
  TaskService(this._tasks, this._projects, this._users, this._attachments);

  final TaskRepository _tasks;
  final ProjectRepository _projects;
  final UserRepository _users;
  final AttachmentService _attachments;

  /// Every matching task, ordered for the board: most urgent first, then
  /// earliest due date (none last), then newest. Filtering by a project
  /// that isn't the caller's is 404.
  Future<List<TaskView>> list(
    int adminId,
    TaskFilter filter, {
    int? visibleTo,
  }) async {
    if (visibleTo != null &&
        filter.assigneeId != null &&
        filter.assigneeId != visibleTo) {
      return const [];
    }
    if (filter.projectId != null) {
      await _ownedProject(adminId, filter.projectId, notFound: true);
    }
    final search = filter.search?.trim();
    final tasks = await _tasks.findAllByAdmin(adminId, (
      projectId: filter.projectId,
      withoutProject: filter.withoutProject,
      status: filter.status,
      assigneeId: visibleTo ?? filter.assigneeId,
      search: (search == null || search.isEmpty) ? null : search,
    ));
    tasks.sort(boardOrder);
    return viewsOf(tasks);
  }

  /// [tasks] with their project, assignee and files, in the same order.
  /// Does not check who may see them.
  Future<List<TaskView>> viewsOf(List<Task> tasks) async {
    if (tasks.isEmpty) return const [];
    final projects = {
      for (final p in await _projects.findByIds({
        for (final t in tasks)
          if (t.projectId != null) t.projectId!,
      }))
        p.id: p,
    };
    final assignees = {
      for (final u in await _users.findByIds({
        for (final t in tasks)
          if (t.assigneeId != null) t.assigneeId!,
      }))
        u.id: u,
    };
    final attachments = await _attachments.of(AttachmentTarget.task, [
      for (final t in tasks) t.id,
    ]);
    return [
      for (final t in tasks)
        (
          task: t,
          project: projects[t.projectId],
          assignee: assignees[t.assigneeId],
          attachments: attachments[t.id] ?? const [],
        ),
    ];
  }

  Future<TaskView> getById(int adminId, int id, {int? visibleTo}) async =>
      _view(await _owned(adminId, id, visibleTo));

  /// File [attachmentId] of task [id], for a download.
  Future<AttachmentContent> attachment(
    int adminId,
    int id,
    int attachmentId, {
    int? visibleTo,
  }) async {
    await _owned(adminId, id, visibleTo);
    return _attachments.content(AttachmentTarget.task, id, attachmentId);
  }

  /// [by] is the caller: they can attach only what they uploaded.
  Future<TaskView> create(
    int adminId,
    CreateTaskDto dto, {
    required AccountRef by,
    int? visibleTo,
  }) async {
    final project = await _ownedProject(adminId, dto.projectId);
    final assignee = await _ownedAssignee(adminId, dto.assigneeId ?? visibleTo);
    final files = await _attachments.staged(by, dto.attachmentIds);
    final task = await _tasks.create(
      Task(
        id: 0,
        title: dto.title,
        description: _blankToNull(dto.description),
        status: dto.status,
        priority: dto.priority,
        dueDate: _day(dto.dueDate),
        projectId: project?.id,
        assigneeId: assignee?.id,
        adminId: adminId,
        createdAt: DateTime.now(),
      ),
    );
    await _attachments.link(files, AttachmentTarget.task, task.id);
    return _view(task);
  }

  /// Partial update. Moving a card on the board is `{status}` only.
  Future<TaskView> update(
    int adminId,
    int id,
    UpdateTaskDto dto, {
    required AccountRef by,
    int? visibleTo,
  }) async {
    final existing = await _owned(adminId, id, visibleTo);
    if (dto.sent('projectId')) await _ownedProject(adminId, dto.projectId);
    if (dto.sent('assigneeId')) await _ownedAssignee(adminId, dto.assigneeId);
    await _attachments.change(
      by,
      AttachmentTarget.task,
      id,
      add: dto.addAttachmentIds,
      remove: dto.removeAttachmentIds,
    );

    final updated = await _tasks.update(
      existing.copyWith(
        title: dto.title ?? existing.title,
        description: dto.sent('description')
            ? _blankToNull(dto.description)
            : existing.description,
        status: dto.status ?? existing.status,
        priority: dto.priority ?? existing.priority,
        dueDate: dto.sent('dueDate') ? _day(dto.dueDate) : existing.dueDate,
        projectId: dto.sent('projectId') ? dto.projectId : existing.projectId,
        assigneeId: dto.sent('assigneeId')
            ? dto.assigneeId
            : existing.assigneeId,
        updatedAt: DateTime.now(),
      ),
    );
    return _view(updated);
  }

  Future<void> delete(int adminId, int id, {int? visibleTo}) async {
    await _owned(adminId, id, visibleTo);
    final deleted = await _attachments.deletingFiles(
      (repo) async => [
        for (final a in await repo.findFor(AttachmentTarget.task, {id}))
          a.storageKey,
      ],
      () => _tasks.delete(id),
    );
    if (!deleted) {
      throw NotFoundException('Task $id not found');
    }
  }

  /// Board order: priority (urgent first), due date (earliest first, none
  /// last), then newest first.
  static int boardOrder(Task a, Task b) {
    final byPriority = b.priority.index.compareTo(a.priority.index);
    if (byPriority != 0) return byPriority;
    final (da, db) = (a.dueDate, b.dueDate);
    if (da != db) {
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    }
    return b.id.compareTo(a.id);
  }

  Future<Task> _owned(int adminId, int id, [int? visibleTo]) async {
    final task = await _tasks.findById(id);
    if (task == null ||
        task.adminId != adminId ||
        (visibleTo != null && task.assigneeId != visibleTo)) {
      throw NotFoundException('Task $id not found');
    }
    return task;
  }

  Future<TaskView> _view(Task t) async => (
    task: t,
    project: t.projectId == null
        ? null
        : await _projects.findById(t.projectId!),
    assignee: t.assigneeId == null
        ? null
        : await _users.findById(t.assigneeId!),
    attachments:
        (await _attachments.of(AttachmentTarget.task, [t.id]))[t.id] ??
        const [],
  );

  /// The caller's project [id] (`null` = none). Someone else's or a missing
  /// one is 422 on `projectId`, or 404 when [notFound] (a path/query
  /// filter rather than a body field).
  Future<Project?> _ownedProject(
    int adminId,
    int? id, {
    bool notFound = false,
  }) async {
    if (id == null) return null;
    final project = await _projects.findById(id);
    if (project == null || project.adminId != adminId) {
      if (notFound) throw NotFoundException('Project $id not found');
      throw ValidationException({'projectId': 'Project $id not found'});
    }
    return project;
  }

  Future<User?> _ownedAssignee(int adminId, int? id) async {
    if (id == null) return null;
    final user = await _users.findById(id);
    if (user == null || user.adminId != adminId) {
      throw ValidationException({'assigneeId': 'User $id not found'});
    }
    return user;
  }

  /// Schemas already checked the format; `null` stays `null`.
  static DateTime? _day(String? value) =>
      value == null ? null : parseDay(value);

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
