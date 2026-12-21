import '../../../core/network/api_exception.dart';
import '../models/task.dart';
import '../models/task_requests.dart';
import 'tasks_api.dart';

/// Task use cases over [TasksApi]. Throws only [ApiException].
class TasksRepository {
  TasksRepository(this._api);

  final TasksApi _api;

  Future<List<Task>> list({TaskFilter filter = const TaskFilter()}) {
    final search = filter.search?.trim();
    return _guard(
      () async => (await _api.list(
        projectId: filter.projectId,
        withoutProject: filter.projectId == null && filter.withoutProject
            ? true
            : null,
        search: (search == null || search.isEmpty) ? null : search,
      )).data,
    );
  }

  Future<Task> create(TaskRequest request) =>
      _guard(() async => (await _api.create(request)).data);

  Future<Task> update(int id, TaskRequest request) =>
      _guard(() async => (await _api.update(id, request)).data);

  /// Moves the task to another board column.
  Future<Task> move(int id, TaskStatus status) =>
      _guard(() async => (await _api.move(id, TaskMoveRequest(status))).data);

  Future<void> delete(int id) => _guard(() => _api.delete(id));

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
