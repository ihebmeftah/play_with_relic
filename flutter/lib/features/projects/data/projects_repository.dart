import '../../../core/network/api_exception.dart';
import '../../../core/network/paged_response.dart';
import '../models/project.dart';
import '../models/project_requests.dart';
import 'projects_api.dart';

/// Project use cases over [ProjectsApi]. Throws only [ApiException].
class ProjectsRepository {
  ProjectsRepository(this._api);

  final ProjectsApi _api;

  static const pageSize = 12;

  Future<PagedResponse<Project>> list({
    int page = 1,
    ProjectFilter filter = const ProjectFilter(),
  }) {
    final search = filter.search?.trim();
    return _guard(
      () => _api.list(
        page: page,
        pageSize: pageSize,
        status: filter.status?.name,
        priority: filter.priority?.name,
        search: (search == null || search.isEmpty) ? null : search,
      ),
    );
  }

  /// One project (details page).
  Future<Project> get(int id) => _guard(() async => (await _api.get(id)).data);

  /// Up to 100 projects, newest first (pickers such as the task form).
  Future<List<Project>> allProjects() =>
      _guard(() async => (await _api.list(pageSize: 100)).data);

  Future<Project> create(ProjectRequest request) =>
      _guard(() async => (await _api.create(request)).data);

  Future<Project> update(int id, ProjectRequest request) =>
      _guard(() async => (await _api.update(id, request)).data);

  Future<void> delete(int id) => _guard(() => _api.delete(id));

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
