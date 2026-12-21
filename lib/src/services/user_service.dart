import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../entities/page.dart';
import '../entities/user.dart';
import '../repositories/admin_repository.dart';
import '../repositories/department_repository.dart';
import '../repositories/user_repository.dart';
import 'email_rules.dart';

/// Business logic for users. Every operation is scoped to the calling
/// admin ([adminId]): an admin only sees and manages their own users, and
/// another admin's user is reported as 404. A user's department must be
/// one of the same admin's departments (422 otherwise). Knows nothing
/// about HTTP.
class UserService {
  UserService(this._users, this._admins, this._departments, this._hasher);

  final UserRepository _users;
  final AdminRepository _admins;
  final DepartmentRepository _departments;
  final PasswordHasher _hasher;

  /// One page of the caller's users, optionally only one department.
  Future<Page<User>> list(
    int adminId,
    PageRequest request, {
    int? departmentId,
  }) => _users.findPageByAdmin(adminId, request, departmentId: departmentId);

  Future<User> getById(int adminId, int id) async {
    final user = await _users.findById(id);
    if (user == null || user.adminId != adminId) {
      throw NotFoundException('User $id not found');
    }
    return user;
  }

  Future<User> create(int adminId, CreateUserDto dto) async {
    await ensureEmailFree(dto.email, admins: _admins, users: _users);
    await _ensureDepartment(adminId, dto.departmentId);
    return _users.create(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
      adminId: adminId,
      departmentId: dto.departmentId,
    );
  }

  Future<User> update(int adminId, int id, UpdateUserDto dto) async {
    final existing = await getById(adminId, id);
    if (dto.email != null && dto.email != existing.email) {
      await ensureEmailFree(dto.email!, admins: _admins, users: _users);
    }
    if (dto.departmentIdProvided) {
      await _ensureDepartment(adminId, dto.departmentId);
    }
    return _users.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        email: dto.email ?? existing.email,
        departmentId: dto.departmentIdProvided
            ? dto.departmentId
            : existing.departmentId,
        updatedAt: DateTime.now(),
      ),
      passwordHash: dto.password == null ? null : _hasher.hash(dto.password!),
    );
  }

  /// `null` (no department) is always fine; otherwise it must be one of
  /// the caller's departments.
  Future<void> _ensureDepartment(int adminId, int? departmentId) async {
    if (departmentId == null) return;
    final department = await _departments.findById(departmentId);
    if (department == null || department.adminId != adminId) {
      throw ValidationException({
        'departmentId': 'Department $departmentId not found',
      });
    }
  }

  Future<void> delete(int adminId, int id) async {
    await getById(adminId, id);
    if (!await _users.delete(id)) {
      throw NotFoundException('User $id not found');
    }
  }
}
