import 'package:orm/postgres.dart' show UniqueViolationException;
import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/role.dart';
import '../entities/user.dart';
import '../models/models.dart';

/// A user together with their password hash — only for login checks.
typedef UserCredentials = ({User user, String passwordHash});

/// Data-access contract for users.
abstract interface class UserRepository {
  Future<List<User>> findAll();
  Future<User?> findById(int id);
  Future<User?> findByEmail(String email);
  Future<UserCredentials?> findCredentialsByEmail(String email);
  Future<int> countByRole(Role role);
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required Role role,
  });
  Future<User> createAdminOnly({
    required String name,
    required String email,
    required String passwordHash,
  });

  /// Saves name/email/role/updatedAt; also replaces the hash if given.
  Future<User> update(User user, {String? passwordHash});
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmUserRepository implements UserRepository {
  OrmUserRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<User>> findAll() async {
    final rows = await _db.users.orderBy(id: asc).all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<User?> findById(int id) async => (await _db.users.get(id))?.toEntity();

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
  Future<int> countByRole(Role role) =>
      _db.users.where(role: eq(role.name)).count();

  @override
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required Role role,
  }) => _guardUnique(() async {
    // orm has no `DEFAULT now()`: timestamps are set by the application.
    final row = await _db.users.create(
      name: name,
      email: email,
      passwordHash: passwordHash,
      role: role.name,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  });

  @override
  Future<User> createAdminOnly({
    required String name,
    required String email,
    required String passwordHash,
  }) => _guardUnique(() async {
    final row = await _db.users.create(
      name: name,
      email: email,
      passwordHash: passwordHash,
      role: Role.admin.name,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  });

  @override
  Future<User> update(User user, {String? passwordHash}) =>
      _guardUnique(() async {
        final updatedAt = user.updatedAt ?? DateTime.now();
        // Generated `update` treats an omitted argument as "unchanged".
        final row = passwordHash == null
            ? await _db.users.update(
                user.id,
                name: user.name,
                email: user.email,
                role: user.role.name,
                updatedAt: updatedAt,
              )
            : await _db.users.update(
                user.id,
                name: user.name,
                email: user.email,
                role: user.role.name,
                updatedAt: updatedAt,
                passwordHash: passwordHash,
              );
        if (row == null) throw NotFoundException('User ${user.id} not found');
        return row.toEntity();
      });

  @override
  Future<bool> delete(int id) async => await _db.users.delete(id) > 0;

  Future<UserRow?> _rowByEmail(String email) async {
    final rows = await _db.users.where(email: eq(email)).limit(1).all();
    return rows.isEmpty ? null : rows.single;
  }

  /// Turns a Postgres unique violation (race between check and insert)
  /// into a 409 instead of a 500.
  Future<T> _guardUnique<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UniqueViolationException {
      throw const ConflictException('Email is already in use');
    }
  }
}

extension on UserRow {
  User toEntity() => User(
    id: id,
    name: name,
    email: email,
    role: Role.parse(role),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
