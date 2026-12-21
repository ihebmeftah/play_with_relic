import '../core/exceptions/app_exception.dart';
import '../dtos/department/create_department_dto.dart';
import '../dtos/department/update_department_dto.dart';
import '../entities/department.dart';
import '../repositories/department_repository.dart';

/// A department with the number of users in it.
typedef DepartmentSummary = ({Department department, int userCount});

/// Business logic for departments. Like users, every operation is scoped
/// to the calling admin ([adminId]); another admin's department is 404.
/// Names are unique per admin (409). Knows nothing about HTTP.
class DepartmentService {
  DepartmentService(this._departments);

  final DepartmentRepository _departments;

  Future<List<DepartmentSummary>> list(int adminId) async {
    final departments = await _departments.findAllByAdmin(adminId);
    final counts = await _departments.userCounts(adminId);
    return [
      for (final d in departments)
        (department: d, userCount: counts[d.id] ?? 0),
    ];
  }

  Future<DepartmentSummary> getById(int adminId, int id) async =>
      _summary(adminId, await _owned(adminId, id));

  Future<DepartmentSummary> create(int adminId, CreateDepartmentDto dto) async {
    await _ensureNameFree(adminId, dto.name);
    final department = await _departments.create(
      name: dto.name,
      description: _blankToNull(dto.description),
      adminId: adminId,
    );
    return (department: department, userCount: 0);
  }

  Future<DepartmentSummary> update(
    int adminId,
    int id,
    UpdateDepartmentDto dto,
  ) async {
    final existing = await _owned(adminId, id);
    if (dto.name != null && dto.name != existing.name) {
      await _ensureNameFree(adminId, dto.name!);
    }
    final updated = await _departments.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        description: dto.descriptionProvided
            ? _blankToNull(dto.description)
            : existing.description,
        updatedAt: DateTime.now(),
      ),
    );
    return _summary(adminId, updated);
  }

  /// Deletes the department; its users stay, without a department.
  Future<void> delete(int adminId, int id) async {
    await _owned(adminId, id);
    if (!await _departments.delete(id)) {
      throw NotFoundException('Department $id not found');
    }
  }

  /// The department if it exists **and** belongs to [adminId]; 404 otherwise.
  Future<Department> _owned(int adminId, int id) async {
    final department = await _departments.findById(id);
    if (department == null || department.adminId != adminId) {
      throw NotFoundException('Department $id not found');
    }
    return department;
  }

  Future<DepartmentSummary> _summary(int adminId, Department d) async {
    final counts = await _departments.userCounts(adminId);
    return (department: d, userCount: counts[d.id] ?? 0);
  }

  Future<void> _ensureNameFree(int adminId, String name) async {
    if (await _departments.findByName(adminId, name) != null) {
      throw ConflictException('Department "$name" already exists');
    }
  }

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
