import '../../core/cache/cache_versions.dart';
import '../../core/cache/key_value_store.dart';
import '../../entities/page.dart';
import '../../entities/project.dart';
import '../../entities/task.dart';
import '../project_repository.dart';
import '../task_repository.dart';

/// [TaskRepository] decorator: every write bumps its workspace's
/// [CacheVersions], so cached dashboards are rebuilt on the next read.
class VersionedTaskRepository implements TaskRepository {
  VersionedTaskRepository(this._inner, KeyValueStore store)
    : _versions = CacheVersions(store);

  final TaskRepository _inner;
  final CacheVersions _versions;

  Future<void> _bump(int adminId) =>
      _versions.bump(CacheVersions.workspace(adminId));

  @override
  Future<List<Task>> findAllByAdmin(int adminId, TaskFilter filter) =>
      _inner.findAllByAdmin(adminId, filter);

  @override
  Future<Task?> findById(int id) => _inner.findById(id);

  @override
  Future<Task> create(Task task) async {
    final created = await _inner.create(task);
    await _bump(created.adminId);
    return created;
  }

  @override
  Future<Task> update(Task task) async {
    final saved = await _inner.update(task);
    await _bump(saved.adminId);
    return saved;
  }

  @override
  Future<bool> delete(int id) async {
    final task = await _inner.findById(id);
    final deleted = await _inner.delete(id);
    if (task != null) await _bump(task.adminId);
    return deleted;
  }
}

/// [ProjectRepository] decorator, like [VersionedTaskRepository].
class VersionedProjectRepository implements ProjectRepository {
  VersionedProjectRepository(this._inner, KeyValueStore store)
    : _versions = CacheVersions(store);

  final ProjectRepository _inner;
  final CacheVersions _versions;

  Future<void> _bump(int adminId) =>
      _versions.bump(CacheVersions.workspace(adminId));

  @override
  Future<Page<Project>> findPageByAdmin(
    int adminId,
    PageRequest request,
    ProjectFilter filter, {
    int? visibleTo,
  }) => _inner.findPageByAdmin(adminId, request, filter, visibleTo: visibleTo);

  @override
  Future<Project?> findById(int id) => _inner.findById(id);

  @override
  Future<List<Project>> findAllByAdmin(int adminId, {int? visibleTo}) =>
      _inner.findAllByAdmin(adminId, visibleTo: visibleTo);

  @override
  Future<Set<int>> idsVisibleTo(int adminId, int userId) =>
      _inner.idsVisibleTo(adminId, userId);

  @override
  Future<List<Project>> findByIds(Iterable<int> ids) => _inner.findByIds(ids);

  @override
  Future<Project> create(Project project) async {
    final created = await _inner.create(project);
    await _bump(created.adminId);
    return created;
  }

  @override
  Future<Project> update(Project project) async {
    final saved = await _inner.update(project);
    await _bump(saved.adminId);
    return saved;
  }

  @override
  Future<bool> delete(int id) async {
    final project = await _inner.findById(id);
    final deleted = await _inner.delete(id);
    if (project != null) await _bump(project.adminId);
    return deleted;
  }
}
