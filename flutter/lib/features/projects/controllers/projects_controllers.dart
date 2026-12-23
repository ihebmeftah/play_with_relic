import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../../core/network/paged_response.dart';
import '../../attachments/controllers/attachments_controllers.dart';
import '../../attachments/models/attachment.dart';
import '../../auth/controllers/session_controller.dart';
import '../../team/controllers/team_controllers.dart';
import '../../team/models/team_member.dart';
import '../data/projects_repository.dart';
import '../models/project.dart';
import '../models/project_requests.dart';

part 'projects_controllers.g.dart';

@Riverpod(keepAlive: true)
ProjectsRepository projectsRepository(Ref ref) => getIt<ProjectsRepository>();

/// One page of projects (newest first) matching [filter].
@riverpod
Future<PagedResponse<Project>> projects(
  Ref ref, {
  int page = 1,
  ProjectFilter filter = const ProjectFilter(),
}) {
  ref.watch(accessProvider);
  return ref.watch(projectsRepositoryProvider).list(page: page, filter: filter);
}

/// One project, for its details page.
@riverpod
Future<Project> projectDetail(Ref ref, int id) {
  ref.watch(accessProvider);
  return ref.watch(projectsRepositoryProvider).get(id);
}

/// Projects a task can belong to (up to 100, newest first).
@riverpod
Future<List<Project>> projectOptions(Ref ref) {
  ref.watch(accessProvider);
  return ref.watch(projectsRepositoryProvider).allProjects();
}

/// Users that can lead a project (the caller's team, up to 100).
@riverpod
Future<List<TeamMember>> leadOptions(Ref ref) {
  ref.watch(accessProvider);
  return ref.watch(teamRepositoryProvider).allMembers();
}

/// Create/edit project form. Refreshes the project list on success.
@riverpod
class ProjectFormController extends _$ProjectFormController {
  @override
  FutureOr<void> build() {}

  /// Uploads [files] first, then creates the project with them.
  Future<bool> create(
    ProjectRequest request, {
    List<DraftFile> files = const [],
  }) => _run(files, (repo, ids) => repo.create(request.withFiles(create: ids)));

  /// Uploads [files] first, then saves; [removed] attachments are deleted.
  Future<bool> edit(
    int id,
    ProjectRequest request, {
    List<DraftFile> files = const [],
    Set<int> removed = const {},
  }) => _run(
    files,
    (repo, ids) =>
        repo.update(id, request.withFiles(add: ids, remove: removed.toList())),
  );

  Future<bool> _run(
    List<DraftFile> files,
    Future<Object?> Function(ProjectsRepository repo, List<int> ids) action,
  ) async {
    if (state.isLoading) return false;
    final repo = ref.read(projectsRepositoryProvider);
    final attachments = ref.read(attachmentsRepositoryProvider);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () async => action(repo, await attachments.uploadAll(files)),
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
      ..invalidate(projectsProvider)
      ..invalidate(projectDetailProvider)
      ..invalidate(projectOptionsProvider);
    return true;
  }
}

/// Deletes projects. Returns `null` on success, or the error to toast.
/// Views must `ref.watch` it so auto-dispose doesn't kill it mid-call.
@riverpod
class ProjectDeleteController extends _$ProjectDeleteController {
  @override
  FutureOr<void> build() {}

  Future<Object?> delete(int id) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(projectsRepositoryProvider).delete(id),
    );
    if (!ref.mounted) return result.error;
    state = result;
    if (result.hasError) return result.error;
    ref
      ..invalidate(projectsProvider)
      ..invalidate(projectOptionsProvider);
    return null;
  }
}
