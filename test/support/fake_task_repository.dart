import 'package:play_with_relic/src/entities/task.dart';
import 'package:play_with_relic/src/repositories/task_repository.dart';

/// In-memory [TaskRepository] for unit tests (no DB).
class FakeTaskRepository implements TaskRepository {
  final _rows = <int, Task>{};
  var _nextId = 1;

  @override
  Future<List<Task>> findAllByAdmin(int adminId, TaskFilter filter) async {
    final search = filter.search?.toLowerCase();
    return _rows.values
        .where(
          (t) =>
              t.adminId == adminId &&
              (filter.projectId != null
                  ? t.projectId == filter.projectId
                  : !filter.withoutProject || t.projectId == null) &&
              (filter.status == null || t.status == filter.status) &&
              (filter.assigneeId == null ||
                  t.assigneeId == filter.assigneeId) &&
              (search == null || t.title.toLowerCase().contains(search)),
        )
        .toList()
      ..sort((a, b) => b.id.compareTo(a.id));
  }

  @override
  Future<Task?> findById(int id) async => _rows[id];

  @override
  Future<Task> create(Task task) async {
    final t = task.copyWith(id: _nextId++, createdAt: DateTime.now());
    return _rows[t.id] = t;
  }

  @override
  Future<Task> update(Task task) async => _rows[task.id] = task;

  @override
  Future<bool> delete(int id) async => _rows.remove(id) != null;
}
