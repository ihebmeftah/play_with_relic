import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../../core/network/paged_response.dart';
import '../../auth/controllers/session_controller.dart';
import '../../inbox/controllers/inbox_controllers.dart';
import '../data/team_repository.dart';
import '../models/department.dart';
import '../models/team_member.dart';
import '../models/team_requests.dart';

part 'team_controllers.g.dart';

@Riverpod(keepAlive: true)
TeamRepository teamRepository(Ref ref) => getIt<TeamRepository>();

/// All of the caller's departments (by name, with member counts).
@riverpod
Future<List<Department>> departments(Ref ref) {
  ref.watch(accessProvider);
  return ref.watch(teamRepositoryProvider).departments();
}

/// One page of members, optionally only one department.
@riverpod
Future<PagedResponse<TeamMember>> members(
  Ref ref, {
  int page = 1,
  int? departmentId,
}) {
  ref.watch(accessProvider);
  return ref
      .watch(teamRepositoryProvider)
      .members(page: page, departmentId: departmentId);
}

/// Create/edit member form. Refreshes members and department counts.
@riverpod
class MemberFormController extends _$MemberFormController {
  @override
  FutureOr<void> build() {}

  Future<bool> create(CreateMemberRequest request) =>
      _run((repo) => repo.createMember(request));

  Future<bool> edit(int id, UpdateMemberRequest request) =>
      _run((repo) => repo.updateMember(id, request));

  Future<bool> _run(Future<Object?> Function(TeamRepository) action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => action(ref.read(teamRepositoryProvider)),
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
    ref
      ..invalidate(membersProvider)
      ..invalidate(departmentsProvider);
    return true;
  }
}

/// Create/edit department form. Refreshes the departments list.
@riverpod
class DepartmentFormController extends _$DepartmentFormController {
  @override
  FutureOr<void> build() {}

  Future<bool> create(DepartmentRequest request) =>
      _run((repo) => repo.createDepartment(request));

  Future<bool> edit(int id, DepartmentRequest request) =>
      _run((repo) => repo.updateDepartment(id, request));

  Future<bool> _run(Future<Object?> Function(TeamRepository) action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => action(ref.read(teamRepositoryProvider)),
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
    ref.invalidate(departmentsProvider);
    return true;
  }
}

/// Deletes members and departments. Returns `null` on success, or the
/// error for the view to toast.
@riverpod
class TeamDeleteController extends _$TeamDeleteController {
  @override
  FutureOr<void> build() {}

  Future<Object?> deleteMember(int id) => _run((repo) => repo.deleteMember(id));

  /// The department's members stay, without a department.
  Future<Object?> deleteDepartment(int id) =>
      _run((repo) => repo.deleteDepartment(id));

  Future<Object?> _run(Future<void> Function(TeamRepository) action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => action(ref.read(teamRepositoryProvider)),
    );
    if (!ref.mounted) return result.error;
    state = result;
    if (result.hasError) return result.error;
    ref
      ..invalidate(membersProvider)
      ..invalidate(departmentsProvider);
    return null;
  }
}

/// Activates or deactivates a member. Returns `null` on success, or the
/// error for the view to toast.
@riverpod
class MemberStatusController extends _$MemberStatusController {
  @override
  FutureOr<void> build() {}

  Future<Object?> setActive(int id, {required bool active}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () =>
          ref.read(teamRepositoryProvider).setMemberActive(id, active: active),
    );
    if (!ref.mounted) return result.error;
    state = result;
    if (result.hasError) return result.error;
    ref
      ..invalidate(membersProvider)
      ..invalidate(inboxConversationsProvider); // contact.isActive changed
    return null;
  }
}
