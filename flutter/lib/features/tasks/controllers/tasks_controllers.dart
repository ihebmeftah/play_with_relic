import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../auth/controllers/session_controller.dart';
import '../data/tasks_repository.dart';
import '../models/task.dart';
import '../models/task_requests.dart';

part 'tasks_controllers.g.dart';

@Riverpod(keepAlive: true)
TasksRepository tasksRepository(Ref ref) => getIt<TasksRepository>();

/// The tasks of one board ([filter]: a project, standalone tasks, or all),
/// in board order. [move] changes a task's column optimistically.
@riverpod
class TaskBoard extends _$TaskBoard {
  @override
  Future<List<Task>> build(TaskFilter filter) {
    ref.watch(accessProvider);
    return ref.watch(tasksRepositoryProvider).list(filter: filter);
  }

  /// Drag and drop: shows [task] in [status] at once, then saves it.
  /// Returns `null` on success, or the error to toast (the card goes back
  /// to its column).
  Future<Object?> move(Task task, TaskStatus status) async {
    final before = state.value;
    if (before == null || task.status == status) return null;
    state = AsyncData([
      for (final t in before) t.id == task.id ? t.withStatus(status) : t,
    ]);
    try {
      final saved = await ref
          .read(tasksRepositoryProvider)
          .move(task.id, status);
      if (!ref.mounted) return null;
      final current = state.value ?? const <Task>[];
      state = AsyncData([
        for (final t in current) t.id == saved.id ? saved : t,
      ]);
      return null;
    } catch (e) {
      if (!ref.mounted) return e;
      // Revert only this card: other moves may have landed meanwhile.
      final current = state.value ?? before;
      state = AsyncData([for (final t in current) t.id == task.id ? task : t]);
      return e;
    }
  }
}

/// Create/edit task form. Refreshes every board on success.
@riverpod
class TaskFormController extends _$TaskFormController {
  @override
  FutureOr<void> build() {}

  Future<bool> create(TaskRequest request) =>
      _run((repo) => repo.create(request));

  Future<bool> edit(int id, TaskRequest request) =>
      _run((repo) => repo.update(id, request));

  Future<bool> _run(Future<Object?> Function(TasksRepository) action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => action(ref.read(tasksRepositoryProvider)),
    );
    if (!ref.mounted) return false;
    state = switch (result) {
      AsyncError(:final error, :final stackTrace) => AsyncError(
        error,
        stackTrace,
      ),
      _ => const AsyncData(null),
    };
    if (result.hasError) return false;
    ref.invalidate(taskBoardProvider);
    return true;
  }
}

/// Deletes tasks. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
@riverpod
class TaskDeleteController extends _$TaskDeleteController {
  @override
  FutureOr<void> build() {}

  Future<Object?> delete(int id) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(tasksRepositoryProvider).delete(id),
    );
    if (!ref.mounted) return result.error;
    state = result;
    if (result.hasError) return result.error;
    ref.invalidate(taskBoardProvider);
    return null;
  }
}
