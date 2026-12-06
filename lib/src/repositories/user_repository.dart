import 'package:orm/postgres.dart' show UniqueViolationException;
import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/user.dart';
import '../models/models.dart';

/// Data-access contract for users.
abstract interface class UserRepository {
  Future<List<User>> findAll();
  Future<User?> findById(int id);
  Future<User?> findByEmail(String email);
  Future<User> create({required String name, required String email});
  Future<User> update(User user);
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
  Future<User?> findByEmail(String email) async {
    final rows = await _db.users.where(email: eq(email)).limit(1).all();
    return rows.isEmpty ? null : rows.single.toEntity();
  }

  @override
  Future<User> create({required String name, required String email}) =>
      _guardUnique(() async {
        // orm has no `DEFAULT now()`: timestamps are set by the application.
        final row = await _db.users.create(
          name: name,
          email: email,
          createdAt: DateTime.now(),
        );
        return row.toEntity();
      });

  @override
  Future<User> update(User user) => _guardUnique(() async {
    final row = await _db.users.update(
      user.id,
      name: user.name,
      email: user.email,
      updatedAt: user.updatedAt ?? DateTime.now(),
    );
    if (row == null) throw NotFoundException('User ${user.id} not found');
    return row.toEntity();
  });

  @override
  Future<bool> delete(int id) async => await _db.users.delete(id) > 0;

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
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
