import 'package:play_with_relic/src/entities/page.dart';
import 'package:play_with_relic/src/entities/project.dart';
import 'package:play_with_relic/src/repositories/project_repository.dart';

/// In-memory [ProjectRepository] for unit tests (no DB).
class FakeProjectRepository implements ProjectRepository {
  final _rows = <int, Project>{};
  var _nextId = 1;

  @override
  Future<Page<Project>> findPageByAdmin(
    int adminId,
    PageRequest request,
    ProjectFilter filter,
  ) async {
    final search = filter.search?.toLowerCase();
    final matching =
        _rows.values
            .where(
              (p) =>
                  p.adminId == adminId &&
                  (filter.status == null || p.status == filter.status) &&
                  (filter.priority == null || p.priority == filter.priority) &&
                  (filter.departmentId == null ||
                      p.departmentId == filter.departmentId) &&
                  (search == null || p.name.toLowerCase().contains(search)),
            )
            .toList()
          ..sort((a, b) => b.id.compareTo(a.id));
    return Page(
      items: matching
          .skip((request.page - 1) * request.pageSize)
          .take(request.pageSize)
          .toList(),
      total: matching.length,
      page: request.page,
      pageSize: request.pageSize,
    );
  }

  @override
  Future<Project?> findById(int id) async => _rows[id];

  @override
  Future<List<Project>> findByIds(Iterable<int> ids) async => [
    for (final id in ids.toSet()) ?_rows[id],
  ];

  @override
  Future<Project> create(Project project) async {
    final p = project.copyWith(id: _nextId++, createdAt: DateTime.now());
    return _rows[p.id] = p;
  }

  @override
  Future<Project> update(Project project) async => _rows[project.id] = project;

  @override
  Future<bool> delete(int id) async => _rows.remove(id) != null;
}
