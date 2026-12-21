import 'package:play_with_relic/src/entities/department.dart';
import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/repositories/department_repository.dart';

import 'fake_user_repository.dart';

/// In-memory [DepartmentRepository] for unit tests (no DB). Pass the
/// [FakeUserRepository] to get real `userCounts` and SET NULL on delete.
class FakeDepartmentRepository implements DepartmentRepository {
  FakeDepartmentRepository([this._users]);

  final FakeUserRepository? _users;
  final _rows = <int, Department>{};
  var _nextId = 1;

  @override
  Future<List<Department>> findAllByAdmin(int adminId) async =>
      _rows.values.where((d) => d.adminId == adminId).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<Department?> findById(int id) async => _rows[id];

  @override
  Future<Department?> findByName(int adminId, String name) async => _rows.values
      .where((d) => d.adminId == adminId && d.name == name)
      .firstOrNull;

  @override
  Future<Map<int, int>> userCounts(int adminId) async {
    final counts = <int, int>{};
    for (final u in _users?.all ?? const <User>[]) {
      if (u.adminId == adminId && u.departmentId != null) {
        counts.update(u.departmentId!, (c) => c + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  @override
  Future<Department> create({
    required String name,
    String? description,
    required int adminId,
  }) async {
    final d = Department(
      id: _nextId++,
      name: name,
      description: description,
      adminId: adminId,
      createdAt: DateTime.now(),
    );
    return _rows[d.id] = d;
  }

  @override
  Future<Department> update(Department department) async =>
      _rows[department.id] = department;

  @override
  Future<bool> delete(int id) async {
    _users?.clearDepartment(id); // ON DELETE SET NULL
    return _rows.remove(id) != null;
  }
}
