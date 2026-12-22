// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(teamRepository)
final teamRepositoryProvider = TeamRepositoryProvider._();

final class TeamRepositoryProvider
    extends $FunctionalProvider<TeamRepository, TeamRepository, TeamRepository>
    with $Provider<TeamRepository> {
  TeamRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'teamRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$teamRepositoryHash();

  @$internal
  @override
  $ProviderElement<TeamRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TeamRepository create(Ref ref) {
    return teamRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TeamRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TeamRepository>(value),
    );
  }
}

String _$teamRepositoryHash() => r'3c2b1232abf66679939fe621676c9fe197046866';

/// All of the caller's departments (by name, with member counts).

@ProviderFor(departments)
final departmentsProvider = DepartmentsProvider._();

/// All of the caller's departments (by name, with member counts).

final class DepartmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Department>>,
          List<Department>,
          FutureOr<List<Department>>
        >
    with $FutureModifier<List<Department>>, $FutureProvider<List<Department>> {
  /// All of the caller's departments (by name, with member counts).
  DepartmentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'departmentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$departmentsHash();

  @$internal
  @override
  $FutureProviderElement<List<Department>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Department>> create(Ref ref) {
    return departments(ref);
  }
}

String _$departmentsHash() => r'0f55ddff938a50aa3d937c11859b97e655e3d2d7';

/// One page of members, optionally only one department.

@ProviderFor(members)
final membersProvider = MembersFamily._();

/// One page of members, optionally only one department.

final class MembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<PagedResponse<TeamMember>>,
          PagedResponse<TeamMember>,
          FutureOr<PagedResponse<TeamMember>>
        >
    with
        $FutureModifier<PagedResponse<TeamMember>>,
        $FutureProvider<PagedResponse<TeamMember>> {
  /// One page of members, optionally only one department.
  MembersProvider._({
    required MembersFamily super.from,
    required ({int page, int? departmentId}) super.argument,
  }) : super(
         retry: null,
         name: r'membersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$membersHash();

  @override
  String toString() {
    return r'membersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PagedResponse<TeamMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PagedResponse<TeamMember>> create(Ref ref) {
    final argument = this.argument as ({int page, int? departmentId});
    return members(
      ref,
      page: argument.page,
      departmentId: argument.departmentId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$membersHash() => r'7c596ff3d6543bf582dbd76879620b58da4a08a2';

/// One page of members, optionally only one department.

final class MembersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PagedResponse<TeamMember>>,
          ({int page, int? departmentId})
        > {
  MembersFamily._()
    : super(
        retry: null,
        name: r'membersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of members, optionally only one department.

  MembersProvider call({int page = 1, int? departmentId}) => MembersProvider._(
    argument: (page: page, departmentId: departmentId),
    from: this,
  );

  @override
  String toString() => r'membersProvider';
}

/// Create/edit member form. Refreshes members and department counts.

@ProviderFor(MemberFormController)
final memberFormControllerProvider = MemberFormControllerProvider._();

/// Create/edit member form. Refreshes members and department counts.
final class MemberFormControllerProvider
    extends $AsyncNotifierProvider<MemberFormController, void> {
  /// Create/edit member form. Refreshes members and department counts.
  MemberFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'memberFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$memberFormControllerHash();

  @$internal
  @override
  MemberFormController create() => MemberFormController();
}

String _$memberFormControllerHash() =>
    r'c873edfbae89c5ce5ac62e25b84fb6bc3290b44f';

/// Create/edit member form. Refreshes members and department counts.

abstract class _$MemberFormController extends $AsyncNotifier<void> {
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

/// Create/edit department form. Refreshes the departments list.

@ProviderFor(DepartmentFormController)
final departmentFormControllerProvider = DepartmentFormControllerProvider._();

/// Create/edit department form. Refreshes the departments list.
final class DepartmentFormControllerProvider
    extends $AsyncNotifierProvider<DepartmentFormController, void> {
  /// Create/edit department form. Refreshes the departments list.
  DepartmentFormControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'departmentFormControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$departmentFormControllerHash();

  @$internal
  @override
  DepartmentFormController create() => DepartmentFormController();
}

String _$departmentFormControllerHash() =>
    r'ca20d5623394c0750d4b0b3ad782f46ee747222a';

/// Create/edit department form. Refreshes the departments list.

abstract class _$DepartmentFormController extends $AsyncNotifier<void> {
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

/// Deletes members and departments. Returns `null` on success, or the
/// error for the view to toast.

@ProviderFor(TeamDeleteController)
final teamDeleteControllerProvider = TeamDeleteControllerProvider._();

/// Deletes members and departments. Returns `null` on success, or the
/// error for the view to toast.
final class TeamDeleteControllerProvider
    extends $AsyncNotifierProvider<TeamDeleteController, void> {
  /// Deletes members and departments. Returns `null` on success, or the
  /// error for the view to toast.
  TeamDeleteControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'teamDeleteControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$teamDeleteControllerHash();

  @$internal
  @override
  TeamDeleteController create() => TeamDeleteController();
}

String _$teamDeleteControllerHash() =>
    r'027191784a4c6bc5a83462b793d22dcf77fcb2d5';

/// Deletes members and departments. Returns `null` on success, or the
/// error for the view to toast.

abstract class _$TeamDeleteController extends $AsyncNotifier<void> {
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

/// Activates or deactivates a member. Returns `null` on success, or the
/// error for the view to toast.

@ProviderFor(MemberStatusController)
final memberStatusControllerProvider = MemberStatusControllerProvider._();

/// Activates or deactivates a member. Returns `null` on success, or the
/// error for the view to toast.
final class MemberStatusControllerProvider
    extends $AsyncNotifierProvider<MemberStatusController, void> {
  /// Activates or deactivates a member. Returns `null` on success, or the
  /// error for the view to toast.
  MemberStatusControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'memberStatusControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$memberStatusControllerHash();

  @$internal
  @override
  MemberStatusController create() => MemberStatusController();
}

String _$memberStatusControllerHash() =>
    r'abfe208e0fa5e12b8061ac147dc333ef81483bfe';

/// Activates or deactivates a member. Returns `null` on success, or the
/// error for the view to toast.

abstract class _$MemberStatusController extends $AsyncNotifier<void> {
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
