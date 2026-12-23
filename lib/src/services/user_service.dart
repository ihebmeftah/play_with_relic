import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../entities/account_ref.dart';
import '../entities/page.dart';
import '../entities/permission.dart';
import '../entities/realtime_event.dart';
import '../entities/role.dart';
import '../entities/user.dart';
import '../repositories/admin_repository.dart';
import '../repositories/department_repository.dart';
import '../repositories/refresh_token_repository.dart';
import '../repositories/user_repository.dart';
import 'attachment_service.dart';
import 'email_rules.dart';
import 'realtime.dart';

/// Business logic for users. Every operation is scoped to the calling
/// admin ([adminId]): an admin only sees and manages their own users, and
/// another admin's user is reported as 404. A user's department must be
/// one of the same admin's departments (422 otherwise). Deactivating a
/// user revokes their refresh tokens and closes their realtime sockets, so
/// every app they are signed into logs out. Knows nothing about HTTP.
///
/// The caller is the admin, or one of the admin's users holding `users.*`
/// permissions (`actingUserId`): such a user can't set permissions
/// (privilege escalation) and can't change or delete their own account
/// here (that's `/auth/me`): 403.
class UserService {
  UserService(
    this._users,
    this._admins,
    this._departments,
    this._hasher, {
    this._attachments,
    this._refreshTokens,
    this._publisher = const NoopRealtimePublisher(),
    this._presence = const NoPresence(),
  });

  final UserRepository _users;
  final AdminRepository _admins;
  final DepartmentRepository _departments;
  final PasswordHasher _hasher;
  final AttachmentService? _attachments;
  final RefreshTokenRepository? _refreshTokens;
  final RealtimePublisher _publisher;
  final PresenceRegistry _presence;

  /// Whether user [id] is connected right now.
  bool isOnline(int id) =>
      _presence.isOnline(AccountRef(role: Role.user, id: id));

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

  Future<User> create(
    int adminId,
    CreateUserDto dto, {
    int? actingUserId,
  }) async {
    if (actingUserId != null && dto.permissions != null) throw _adminOnly;
    await ensureEmailFree(dto.email, admins: _admins, users: _users);
    await _ensureDepartment(adminId, dto.departmentId);
    return _users.create(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
      adminId: adminId,
      departmentId: dto.departmentId,
      permissions: dto.permissions == null
          ? Permission.defaults
          : _parse(dto.permissions!),
    );
  }

  Future<User> update(
    int adminId,
    int id,
    UpdateUserDto dto, {
    int? actingUserId,
  }) async {
    if (actingUserId != null) {
      if (dto.permissions != null) throw _adminOnly;
      if (actingUserId == id) throw _notYourself;
    }
    final existing = await getById(adminId, id);
    if (dto.email != null && dto.email != existing.email) {
      await ensureEmailFree(dto.email!, admins: _admins, users: _users);
    }
    if (dto.departmentIdProvided) {
      await _ensureDepartment(adminId, dto.departmentId);
    }
    final updated = await _users.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        email: dto.email ?? existing.email,
        departmentId: dto.departmentIdProvided
            ? dto.departmentId
            : existing.departmentId,
        isActive: dto.isActive ?? existing.isActive,
        permissions: dto.permissions == null
            ? existing.permissions
            : _parse(dto.permissions!),
        updatedAt: DateTime.now(),
      ),
      passwordHash: dto.password == null ? null : _hasher.hash(dto.password!),
    );
    if (existing.isActive && !updated.isActive) {
      await _refreshTokens?.revokeAllForUser(id);
      _publisher.publish(
        AccountDeactivated(AccountRef(role: Role.user, id: id)),
      );
    } else if (updated.isActive) {
      _publisher.publish(AccountUpdated(AccountRef(role: Role.user, id: id)));
    }
    return updated;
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

  Future<void> delete(int adminId, int id, {int? actingUserId}) async {
    if (actingUserId == id) throw _notYourself;
    await getById(adminId, id);
    // Their messages go with them (cascade), and so do the files in those.
    final deleted =
        await _attachments?.deletingFiles(
          (repo) => repo.keysOfUserMessages(id),
          () => _users.delete(id),
        ) ??
        await _users.delete(id);
    if (!deleted) {
      throw NotFoundException('User $id not found');
    }
  }

  static const _adminOnly = ForbiddenException(
    'Only the admin can change permissions',
  );
  static const _notYourself = ForbiddenException(
    'Manage your own account in settings',
  );

  /// Validated keys (the schema already rejected unknown ones).
  static Set<Permission> _parse(List<String> keys) => {
    for (final k in keys) ?Permission.tryParse(k),
  };
}
