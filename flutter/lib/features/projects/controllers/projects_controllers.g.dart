// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(projectsRepository)
final projectsRepositoryProvider = ProjectsRepositoryProvider._();

final class ProjectsRepositoryProvider
    extends
        $FunctionalProvider<
          ProjectsRepository,
          ProjectsRepository,
          ProjectsRepository
        >
    with $Provider<ProjectsRepository> {
  ProjectsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProjectsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProjectsRepository create(Ref ref) {
    return projectsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectsRepository>(value),
    );
  }
}

String _$projectsRepositoryHash() =>
    r'0b1186e494aee91a0b7922995be0d0b3aa8c2874';

/// One page of projects (newest first) matching [filter].

@ProviderFor(projects)
final projectsProvider = ProjectsFamily._();

/// One page of projects (newest first) matching [filter].

final class ProjectsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PagedResponse<Project>>,
          PagedResponse<Project>,
          FutureOr<PagedResponse<Project>>
        >
    with
        $FutureModifier<PagedResponse<Project>>,
        $FutureProvider<PagedResponse<Project>> {
  /// One page of projects (newest first) matching [filter].
  ProjectsProvider._({
    required ProjectsFamily super.from,
    required ({int page, ProjectFilter filter}) super.argument,
  }) : super(
         retry: null,
         name: r'projectsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectsHash();

  @override
  String toString() {
    return r'projectsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PagedResponse<Project>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PagedResponse<Project>> create(Ref ref) {
    final argument = this.argument as ({int page, ProjectFilter filter});
    return projects(ref, page: argument.page, filter: argument.filter);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectsHash() => r'f6a7d71d56b8d27e2be0a7004136fc9e4cc8a6ac';

/// One page of projects (newest first) matching [filter].

final class ProjectsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PagedResponse<Project>>,
          ({int page, ProjectFilter filter})
        > {
  ProjectsFamily._()
    : super(
        retry: null,
        name: r'projectsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of projects (newest first) matching [filter].

  ProjectsProvider call({
    int page = 1,
    ProjectFilter filter = const ProjectFilter(),
  }) => ProjectsProvider._(argument: (page: page, filter: filter), from: this);

  @override
  String toString() => r'projectsProvider';
}

/// One project, for its details page.

@ProviderFor(projectDetail)
final projectDetailProvider = ProjectDetailFamily._();

/// One project, for its details page.

final class ProjectDetailProvider
    extends $FunctionalProvider<AsyncValue<Project>, Project, FutureOr<Project>>
    with $FutureModifier<Project>, $FutureProvider<Project> {
  /// One project, for its details page.
  ProjectDetailProvider._({
    required ProjectDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'projectDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectDetailHash();

  @override
  String toString() {
    return r'projectDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Project> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Project> create(Ref ref) {
    final argument = this.argument as int;
    return projectDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectDetailHash() => r'f80600c64a64ff86bcb4c3e797557512cbd6d194';

/// One project, for its details page.

final class ProjectDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Project>, int> {
  ProjectDetailFamily._()
    : super(
        retry: null,
        name: r'projectDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One project, for its details page.

  ProjectDetailProvider call(int id) =>
      ProjectDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'projectDetailProvider';
}

/// Projects a task can belong to (up to 100, newest first).

@ProviderFor(projectOptions)
final projectOptionsProvider = ProjectOptionsProvider._();

/// Projects a task can belong to (up to 100, newest first).

final class ProjectOptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Project>>,
          List<Project>,
          FutureOr<List<Project>>
        >
    with $FutureModifier<List<Project>>, $FutureProvider<List<Project>> {
  /// Projects a task can belong to (up to 100, newest first).
  ProjectOptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectOptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectOptionsHash();

  @$internal
  @override
  $FutureProviderElement<List<Project>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Project>> create(Ref ref) {
    return projectOptions(ref);
  }
}

String _$projectOptionsHash() => r'df071bfeaefe88499c5d41860ba92c28887ee3f9';

/// Users that can lead a project (the caller's team, up to 100).

@ProviderFor(leadOptions)
final leadOptionsProvider = LeadOptionsProvider._();

/// Users that can lead a project (the caller's team, up to 100).

final class LeadOptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TeamMember>>,
          List<TeamMember>,
          FutureOr<List<TeamMember>>
        >
    with $FutureModifier<List<TeamMember>>, $FutureProvider<List<TeamMember>> {
  /// Users that can lead a project (the caller's team, up to 100).
  LeadOptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'leadOptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$leadOptionsHash();

  @$internal
  @override
  $FutureProviderElement<List<TeamMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TeamMember>> create(Ref ref) {
    return leadOptions(ref);
  }
}

String _$leadOptionsHash() => r'e7955c78e5fe5027d49d7fe1608828c5d57fb6a4';

/// Create/edit project form. Refreshes the project list on success.

@ProviderFor(ProjectFormController)
final projectFormControllerProvider = ProjectFormControllerProvider._();

/// Create/edit project form. Refreshes the project list on success.
final class ProjectFormControllerProvider
    extends $AsyncNotifierProvider<ProjectFormController, void> {
  /// Create/edit project form. Refreshes the project list on success.
  ProjectFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectFormControllerHash();

  @$internal
  @override
  ProjectFormController create() => ProjectFormController();
}

String _$projectFormControllerHash() =>
    r'0e942fa07dcd2364d29463b6db1997bfe20ad960';

/// Create/edit project form. Refreshes the project list on success.

abstract class _$ProjectFormController extends $AsyncNotifier<void> {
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

/// Deletes projects. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.

@ProviderFor(ProjectDeleteController)
final projectDeleteControllerProvider = ProjectDeleteControllerProvider._();

/// Deletes projects. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
final class ProjectDeleteControllerProvider
    extends $AsyncNotifierProvider<ProjectDeleteController, void> {
  /// Deletes projects. Returns `null` on success, or the error to toast.
  /// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
  ProjectDeleteControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectDeleteControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectDeleteControllerHash();

  @$internal
  @override
  ProjectDeleteController create() => ProjectDeleteController();
}

String _$projectDeleteControllerHash() =>
    r'39217ac034e05244e7223baa158af18b7abd4424';

/// Deletes projects. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.

abstract class _$ProjectDeleteController extends $AsyncNotifier<void> {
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
