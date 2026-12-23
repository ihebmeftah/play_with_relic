// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tasksRepository)
final tasksRepositoryProvider = TasksRepositoryProvider._();

final class TasksRepositoryProvider
    extends
        $FunctionalProvider<TasksRepository, TasksRepository, TasksRepository>
    with $Provider<TasksRepository> {
  TasksRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksRepositoryHash();

  @$internal
  @override
  $ProviderElement<TasksRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TasksRepository create(Ref ref) {
    return tasksRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasksRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasksRepository>(value),
    );
  }
}

String _$tasksRepositoryHash() => r'2ce0743268938d7fb833d62812ca4b264b50a9b1';

/// The tasks of one board ([filter]: a project, standalone tasks, or all),
/// in board order. [move] changes a task's column optimistically.

@ProviderFor(TaskBoard)
final taskBoardProvider = TaskBoardFamily._();

/// The tasks of one board ([filter]: a project, standalone tasks, or all),
/// in board order. [move] changes a task's column optimistically.
final class TaskBoardProvider
    extends $AsyncNotifierProvider<TaskBoard, List<Task>> {
  /// The tasks of one board ([filter]: a project, standalone tasks, or all),
  /// in board order. [move] changes a task's column optimistically.
  TaskBoardProvider._({
    required TaskBoardFamily super.from,
    required TaskFilter super.argument,
  }) : super(
         retry: null,
         name: r'taskBoardProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskBoardHash();

  @override
  String toString() {
    return r'taskBoardProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TaskBoard create() => TaskBoard();

  @override
  bool operator ==(Object other) {
    return other is TaskBoardProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskBoardHash() => r'c66cc689b1dc1c088b1227113aa746f709184bd5';

/// The tasks of one board ([filter]: a project, standalone tasks, or all),
/// in board order. [move] changes a task's column optimistically.

final class TaskBoardFamily extends $Family
    with
        $ClassFamilyOverride<
          TaskBoard,
          AsyncValue<List<Task>>,
          List<Task>,
          FutureOr<List<Task>>,
          TaskFilter
        > {
  TaskBoardFamily._()
    : super(
        retry: null,
        name: r'taskBoardProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The tasks of one board ([filter]: a project, standalone tasks, or all),
  /// in board order. [move] changes a task's column optimistically.

  TaskBoardProvider call(TaskFilter filter) =>
      TaskBoardProvider._(argument: filter, from: this);

  @override
  String toString() => r'taskBoardProvider';
}

/// The tasks of one board ([filter]: a project, standalone tasks, or all),
/// in board order. [move] changes a task's column optimistically.

abstract class _$TaskBoard extends $AsyncNotifier<List<Task>> {
  late final _$args = ref.$arg as TaskFilter;
  TaskFilter get filter => _$args;

  FutureOr<List<Task>> build(TaskFilter filter);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Task>>, List<Task>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Task>>, List<Task>>,
              AsyncValue<List<Task>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Create/edit task form. Refreshes every board on success.

@ProviderFor(TaskFormController)
final taskFormControllerProvider = TaskFormControllerProvider._();

/// Create/edit task form. Refreshes every board on success.
final class TaskFormControllerProvider
    extends $AsyncNotifierProvider<TaskFormController, void> {
  /// Create/edit task form. Refreshes every board on success.
  TaskFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskFormControllerHash();

  @$internal
  @override
  TaskFormController create() => TaskFormController();
}

String _$taskFormControllerHash() =>
    r'9e0ca9909415e63e7cb268d6396ecee0d4cfa4c3';

/// Create/edit task form. Refreshes every board on success.

abstract class _$TaskFormController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Deletes tasks. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.

@ProviderFor(TaskDeleteController)
final taskDeleteControllerProvider = TaskDeleteControllerProvider._();

/// Deletes tasks. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
final class TaskDeleteControllerProvider
    extends $AsyncNotifierProvider<TaskDeleteController, void> {
  /// Deletes tasks. Returns `null` on success, or the error to toast.
  /// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
  TaskDeleteControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskDeleteControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskDeleteControllerHash();

  @$internal
  @override
  TaskDeleteController create() => TaskDeleteController();
}

String _$taskDeleteControllerHash() =>
    r'e786fc61307f34cc997cf7c173e0c1a6c332cb98';

/// Deletes tasks. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.

abstract class _$TaskDeleteController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
