import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/task.dart';
import '../entities/task_enums.dart';
import '../models/models.dart';

/// Filters for [TaskRepository.findAllByAdmin]; `null` = any.
/// [withoutProject] keeps only standalone tasks (ignored when [projectId]
/// is set).
typedef TaskFilter = ({
  int? projectId,
  bool withoutProject,
  TaskStatus? status,
  int? assigneeId,
  String? search,
});

/// Data-access contract for tasks.
abstract interface class TaskRepository {
  /// Every task of [adminId] matching [filter] (`search` = case-insensitive
  /// substring of the title), newest first.
  Future<List<Task>> findAllByAdmin(int adminId, TaskFilter filter);
  Future<Task?> findById(int id);

  /// Inserts [task] (its `id`/`createdAt` are ignored).
  Future<Task> create(Task task);

  /// Saves every field but `id`, `adminId`, `createdAt`.
  Future<Task> update(Task task);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmTaskRepository implements TaskRepository {
  OrmTaskRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Task>> findAllByAdmin(int adminId, TaskFilter filter) async {
    // LIKE is case-sensitive in Postgres: resolve the search to ids with
    // ILIKE first, then keep the typed query for everything else.
    final List<int>? ids = filter.search == null
        ? null
        : await _idsMatching(adminId, filter.search!);
    if (ids != null && ids.isEmpty) return []; // callers sort it

    final rows = await _db.tasks
        .where(
          adminId: eq(adminId),
          projectId: filter.projectId != null
              ? eq<int?>(filter.projectId)
              : filter.withoutProject
              ? eq<int?>(null)
              : null,
          status: filter.status == null ? null : eq(filter.status!.name),
          assigneeId: filter.assigneeId == null
              ? null
              : eq<int?>(filter.assigneeId),
          id: ids == null ? null : oneOf(ids),
        )
        .orderBy(id: desc)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<List<int>> _idsMatching(int adminId, String search) async {
    final escaped = search
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final result = await _db.session.run(
      'SELECT "id" FROM "tasks" WHERE "admin_id" = \$1 '
      'AND "title" ILIKE \$2',
      parameters: [adminId, '%$escaped%'],
    );
    return [for (final row in result.rows) (row[0] as num).toInt()];
  }

  @override
  Future<Task?> findById(int id) async => (await _db.tasks.get(id))?.toEntity();

  @override
  Future<Task> create(Task t) async {
    // orm has no `DEFAULT now()`: timestamps are set by the application.
    final row = await _db.tasks.create(
      title: t.title,
      description: t.description,
      status: t.status.name,
      priority: t.priority.name,
      dueDate: t.dueDate,
      projectId: t.projectId,
      assigneeId: t.assigneeId,
      adminId: t.adminId,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<Task> update(Task t) async {
    final row = await _db.tasks.update(
      t.id,
      title: t.title,
      description: t.description,
      status: t.status.name,
      priority: t.priority.name,
      dueDate: t.dueDate,
      projectId: t.projectId,
      assigneeId: t.assigneeId,
      updatedAt: t.updatedAt ?? DateTime.now(),
    );
    if (row == null) throw NotFoundException('Task ${t.id} not found');
    return row.toEntity();
  }

  @override
  Future<bool> delete(int id) async => await _db.tasks.delete(id) > 0;
}

extension on TaskRow {
  Task toEntity() => Task(
    id: id,
    title: title,
    description: description,
    status: TaskStatus.parse(status),
    priority: TaskPriority.parse(priority),
    dueDate: dueDate?.toUtc(),
    projectId: projectId,
    assigneeId: assigneeId,
    adminId: adminId,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
