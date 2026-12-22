import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/page.dart';
import '../entities/project.dart';
import '../entities/project_enums.dart';
import '../models/models.dart';

/// Filters for [ProjectRepository.findPageByAdmin]; `null` = any.
typedef ProjectFilter = ({
  ProjectStatus? status,
  ProjectPriority? priority,
  int? departmentId,
  String? search,
});

/// Data-access contract for projects.
abstract interface class ProjectRepository {
  /// One page of [adminId]'s projects, newest first, matching [filter]
  /// (`search` = case-insensitive substring of the name).
  /// With [visibleTo], only the projects that user sees without
  /// `projects.viewAll` ([idsVisibleTo]).
  Future<Page<Project>> findPageByAdmin(
    int adminId,
    PageRequest request,
    ProjectFilter filter, {
    int? visibleTo,
  });
  Future<Project?> findById(int id);

  /// Every project of [adminId] (oldest first); with [visibleTo], only
  /// the ones that user sees ([idsVisibleTo]).
  Future<List<Project>> findAllByAdmin(int adminId, {int? visibleTo});

  /// Ids of [adminId]'s projects that user [userId] leads or has a task
  /// assigned in.
  Future<Set<int>> idsVisibleTo(int adminId, int userId);

  /// The projects with these [ids] (any owner; missing ids are skipped).
  Future<List<Project>> findByIds(Iterable<int> ids);

  /// Inserts [project] (its `id`/`createdAt` are ignored).
  Future<Project> create(Project project);

  /// Saves every field but `id`, `adminId`, `createdAt`.
  Future<Project> update(Project project);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmProjectRepository implements ProjectRepository {
  OrmProjectRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Page<Project>> findPageByAdmin(
    int adminId,
    PageRequest request,
    ProjectFilter filter, {
    int? visibleTo,
  }) async {
    final empty = Page<Project>(
      items: const [],
      total: 0,
      page: request.page,
      pageSize: request.pageSize,
    );
    // LIKE is case-sensitive in Postgres: resolve the search to ids with
    // ILIKE first, then keep the typed query for everything else.
    List<int>? ids = filter.search == null
        ? null
        : await _idsMatching(adminId, filter.search!);
    if (visibleTo != null) {
      final visible = await idsVisibleTo(adminId, visibleTo);
      ids = ids == null
          ? visible.toList()
          : ids.where(visible.contains).toList();
    }
    if (ids != null && ids.isEmpty) return empty;

    final scope = _db.projects.where(
      adminId: eq(adminId),
      status: filter.status == null ? null : eq(filter.status!.name),
      priority: filter.priority == null ? null : eq(filter.priority!.name),
      departmentId: filter.departmentId == null
          ? null
          : eq<int?>(filter.departmentId),
      id: ids == null ? null : oneOf(ids),
    );
    final total = await scope.count();
    final rows = await scope
        .orderBy(id: desc)
        .offset((request.page - 1) * request.pageSize)
        .limit(request.pageSize)
        .all();
    return Page(
      items: rows.map((r) => r.toEntity()).toList(),
      total: total,
      page: request.page,
      pageSize: request.pageSize,
    );
  }

  @override
  Future<Set<int>> idsVisibleTo(int adminId, int userId) async {
    final result = await _db.session.run(
      'SELECT "p"."id" FROM "projects" "p" WHERE "p"."admin_id" = \$1 '
      'AND ("p"."lead_id" = \$2 OR EXISTS (SELECT 1 FROM "tasks" "t" '
      'WHERE "t"."project_id" = "p"."id" AND "t"."assignee_id" = \$2))',
      parameters: [adminId, userId],
    );
    return {for (final row in result.rows) (row[0] as num).toInt()};
  }

  Future<List<int>> _idsMatching(int adminId, String search) async {
    final escaped = search
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final result = await _db.session.run(
      'SELECT "id" FROM "projects" WHERE "admin_id" = \$1 '
      'AND "name" ILIKE \$2',
      parameters: [adminId, '%$escaped%'],
    );
    return [for (final row in result.rows) (row[0] as num).toInt()];
  }

  @override
  Future<List<Project>> findAllByAdmin(int adminId, {int? visibleTo}) async {
    final rows = await _db.projects
        .where(adminId: eq(adminId))
        .orderBy(id: asc)
        .all();
    final all = rows.map((r) => r.toEntity());
    if (visibleTo == null) return all.toList();
    final visible = await idsVisibleTo(adminId, visibleTo);
    return all.where((p) => visible.contains(p.id)).toList();
  }

  @override
  Future<Project?> findById(int id) async =>
      (await _db.projects.get(id))?.toEntity();

  @override
  Future<List<Project>> findByIds(Iterable<int> ids) async {
    final unique = ids.toSet().toList();
    if (unique.isEmpty) return const [];
    final rows = await _db.projects.where(id: oneOf(unique)).all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<Project> create(Project p) async {
    // orm has no `DEFAULT now()`: timestamps are set by the application.
    final row = await _db.projects.create(
      name: p.name,
      description: p.description,
      status: p.status.name,
      priority: p.priority.name,
      startDate: p.startDate,
      dueDate: p.dueDate,
      departmentId: p.departmentId,
      leadId: p.leadId,
      adminId: p.adminId,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<Project> update(Project p) async {
    final row = await _db.projects.update(
      p.id,
      name: p.name,
      description: p.description,
      status: p.status.name,
      priority: p.priority.name,
      startDate: p.startDate,
      dueDate: p.dueDate,
      departmentId: p.departmentId,
      leadId: p.leadId,
      updatedAt: p.updatedAt ?? DateTime.now(),
    );
    if (row == null) throw NotFoundException('Project ${p.id} not found');
    return row.toEntity();
  }

  @override
  Future<bool> delete(int id) async => await _db.projects.delete(id) > 0;
}

extension on ProjectRow {
  Project toEntity() => Project(
    id: id,
    name: name,
    description: description,
    status: ProjectStatus.parse(status),
    priority: ProjectPriority.parse(priority),
    startDate: startDate?.toUtc(),
    dueDate: dueDate?.toUtc(),
    departmentId: departmentId,
    leadId: leadId,
    adminId: adminId,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
