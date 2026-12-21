import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/department.dart';
import '../models/models.dart';

/// Data-access contract for departments.
abstract interface class DepartmentRepository {
  /// The departments owned by [adminId], ordered by name.
  Future<List<Department>> findAllByAdmin(int adminId);
  Future<Department?> findById(int id);
  Future<Department?> findByName(int adminId, String name);

  /// How many users each department has, keyed by department id
  /// (departments without users are absent).
  Future<Map<int, int>> userCounts(int adminId);
  Future<Department> create({
    required String name,
    String? description,
    required int adminId,
  });

  /// Saves name/description/updatedAt.
  Future<Department> update(Department department);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmDepartmentRepository implements DepartmentRepository {
  OrmDepartmentRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Department>> findAllByAdmin(int adminId) async {
    final rows = await _db.departments
        .where(adminId: eq(adminId))
        .orderBy(name: asc)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<Department?> findById(int id) async =>
      (await _db.departments.get(id))?.toEntity();

  @override
  Future<Department?> findByName(int adminId, String name) async {
    final rows = await _db.departments
        .where(adminId: eq(adminId), name: eq(name))
        .limit(1)
        .all();
    return rows.isEmpty ? null : rows.single.toEntity();
  }

  @override
  Future<Map<int, int>> userCounts(int adminId) async {
    // One grouped query instead of a COUNT per department.
    final result = await _db.session.run(
      'SELECT "department_id", COUNT(*) FROM "users" '
      'WHERE "admin_id" = \$1 AND "department_id" IS NOT NULL '
      'GROUP BY "department_id"',
      parameters: [adminId],
    );
    return {
      for (final row in result.rows)
        (row[0] as num).toInt(): (row[1] as num).toInt(),
    };
  }

  @override
  Future<Department> create({
    required String name,
    String? description,
    required int adminId,
  }) async {
    // orm has no `DEFAULT now()`: timestamps are set by the application.
    final row = await _db.departments.create(
      name: name,
      description: description,
      adminId: adminId,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<Department> update(Department department) async {
    final row = await _db.departments.update(
      department.id,
      name: department.name,
      description: department.description,
      updatedAt: department.updatedAt ?? DateTime.now(),
    );
    if (row == null) {
      throw NotFoundException('Department ${department.id} not found');
    }
    return row.toEntity();
  }

  @override
  Future<bool> delete(int id) async => await _db.departments.delete(id) > 0;
}

extension on DepartmentRow {
  Department toEntity() => Department(
    id: id,
    name: name,
    description: description,
    adminId: adminId,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
