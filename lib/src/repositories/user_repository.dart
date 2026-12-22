import 'package:orm/postgres.dart'
    show ForeignKeyViolationException, UniqueViolationException;
import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/page.dart';
import '../entities/permission.dart';
import '../entities/user.dart';
import '../models/models.dart';

/// A user together with their password hash — only for login checks.
typedef UserCredentials = ({User user, String passwordHash});

/// Data-access contract for users.
abstract interface class UserRepository {
  /// One page of the users owned by [adminId], ordered by id; only those
  /// in [departmentId] when given.
  Future<Page<User>> findPageByAdmin(
    int adminId,
    PageRequest request, {
    int? departmentId,
  });
  Future<User?> findById(int id);

  /// Every user of [adminId], by id.
  Future<List<User>> findAllByAdmin(int adminId);

  /// The users with these ids (any order; unknown ids are skipped).
  Future<List<User>> findByIds(Iterable<int> ids);
  Future<User?> findByEmail(String email);
  Future<UserCredentials?> findCredentialsByEmail(String email);

  /// The password hash of user [id] (password change), or `null`.
  Future<String?> findPasswordHash(int id);
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    Set<Permission> permissions = Permission.defaults,
  });

  /// Saves name, email, department, `isActive`, avatar, permissions and
  /// `updatedAt` (and the hash when given). The owner ([User.adminId]) never changes.
  Future<User> update(User user, {String? passwordHash});

  /// Records that the user was connected at [at].
  Future<void> touchLastSeen(int id, DateTime at);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmUserRepository implements UserRepository {
  OrmUserRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Page<User>> findPageByAdmin(
    int adminId,
    PageRequest request, {
    int? departmentId,
  }) async {
    final scope = departmentId == null
        ? _db.users.where(adminId: eq(adminId))
        : _db.users.where(adminId: eq(adminId), departmentId: eq(departmentId));
    // Count the unpaged scope; `count()` honours limit/offset otherwise.
    final total = await scope.count();
    final rows = await scope
        .orderBy(id: asc)
        .offset((request.page - 1) * request.pageSize)
        .limit(request.pageSize)
        .all();
    return Page(
      items: rows.map((r) => r.toEntity()).toList(),
      total: total,
      page: request.page,
      pageSize: request.pageSize,
    );
  }

  @override
  Future<User?> findById(int id) async => (await _db.users.get(id))?.toEntity();

  @override
  Future<List<User>> findAllByAdmin(int adminId) async {
    final rows = await _db.users
        .where(adminId: eq(adminId))
        .orderBy(id: asc)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<User>> findByIds(Iterable<int> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _db.users.where(id: oneOf(ids.toSet())).all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<User?> findByEmail(String email) async =>
      (await _rowByEmail(email))?.toEntity();

  @override
  Future<UserCredentials?> findCredentialsByEmail(String email) async {
    final row = await _rowByEmail(email);
    return row == null
        ? null
        : (user: row.toEntity(), passwordHash: row.passwordHash);
  }

  @override
  Future<String?> findPasswordHash(int id) async =>
      (await _db.users.get(id))?.passwordHash;

  @override
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    Set<Permission> permissions = Permission.defaults,
  }) => _guard(() async {
    // orm has no `DEFAULT now()`: timestamps are set by the application.
    final row = await _db.users.create(
      name: name,
      email: email,
      passwordHash: passwordHash,
      adminId: adminId,
      departmentId: departmentId,
      createdAt: DateTime.now(),
      permissions: Permission.encode(permissions),
    );
    return row.toEntity();
  });

  @override
  Future<User> update(User user, {String? passwordHash}) => _guard(() async {
    final updatedAt = user.updatedAt ?? DateTime.now();
    // Generated `update` treats an omitted argument as "unchanged".
    final row = passwordHash == null
        ? await _db.users.update(
            user.id,
            name: user.name,
            email: user.email,
            departmentId: user.departmentId,
            isActive: user.isActive,
            avatar: user.avatar,
            permissions: Permission.encode(user.permissions),
            updatedAt: updatedAt,
          )
        : await _db.users.update(
            user.id,
            name: user.name,
            email: user.email,
            departmentId: user.departmentId,
            isActive: user.isActive,
            avatar: user.avatar,
            permissions: Permission.encode(user.permissions),
            updatedAt: updatedAt,
            passwordHash: passwordHash,
          );
    if (row == null) throw NotFoundException('User ${user.id} not found');
    return row.toEntity();
  });

  @override
  Future<void> touchLastSeen(int id, DateTime at) async {
    await _db.users.update(id, lastSeenAt: at);
  }

  @override
  Future<bool> delete(int id) async => await _db.users.delete(id) > 0;

  Future<UserRow?> _rowByEmail(String email) async {
    final rows = await _db.users.where(email: eq(email)).limit(1).all();
    return rows.isEmpty ? null : rows.single;
  }

  /// Turns constraint violations (e.g. a race between check and insert, or
  /// the owning admin deleted meanwhile) into 409 instead of 500.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UniqueViolationException {
      throw const ConflictException('Email is already in use');
    } on ForeignKeyViolationException {
      throw const ConflictException(
        'The owning admin or the department no longer exists',
      );
    }
  }
}

extension on UserRow {
  User toEntity() => User(
    id: id,
    name: name,
    email: email,
    adminId: adminId,
    departmentId: departmentId,
    createdAt: createdAt,
    updatedAt: updatedAt,
    isActive: isActive,
    lastSeenAt: lastSeenAt,
    avatar: avatar,
    permissions: Permission.decode(permissions),
  );
}
