import 'package:drift/drift.dart';
import 'package:drift_postgres/drift_postgres.dart';
import 'package:postgres/postgres.dart';

import '../core/exceptions/app_exception.dart';
import '../database/app_database.dart';
import '../entities/user.dart';

/// Data-access contract for users.
abstract interface class UserRepository {
  Future<List<User>> findAll();
  Future<User?> findById(int id);
  Future<User?> findByEmail(String email);
  Future<User> create({required String name, required String email});
  Future<User> update(User user);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using drift.
class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db);

  final AppDatabase _db;

  $UsersTable get _users => _db.users;

  @override
  Future<List<User>> findAll() async {
    final rows = await (_db.select(
      _users,
    )..orderBy([(u) => OrderingTerm.asc(u.id)])).get();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<User?> findById(int id) async {
    final row = await (_db.select(
      _users,
    )..where((u) => u.id.equals(id))).getSingleOrNull();
    return row?.toEntity();
  }

  @override
  Future<User?> findByEmail(String email) async {
    final row = await (_db.select(
      _users,
    )..where((u) => u.email.equals(email))).getSingleOrNull();
    return row?.toEntity();
  }

  @override
  Future<User> create({required String name, required String email}) =>
      _guardUnique(() async {
        final row = await _db
            .into(_users)
            .insertReturning(UsersCompanion.insert(name: name, email: email));
        return row.toEntity();
      });

  @override
  Future<User> update(User user) => _guardUnique(() async {
    final rows = await (_db.update(_users)..where((u) => u.id.equals(user.id)))
        .writeReturning(
          UsersCompanion(
            name: Value(user.name),
            email: Value(user.email),
            updatedAt: Value(PgDateTime(user.updatedAt ?? DateTime.now())),
          ),
        );
    if (rows.isEmpty) throw NotFoundException('User ${user.id} not found');
    return rows.single.toEntity();
  });

  @override
  Future<bool> delete(int id) async =>
      await (_db.delete(_users)..where((u) => u.id.equals(id))).go() > 0;

  /// Turns a Postgres unique violation (race between check and insert)
  /// into a 409 instead of a 500.
  Future<T> _guardUnique<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ServerException catch (e) {
      if (e.code == '23505') {
        throw const ConflictException('Email is already in use');
      }
      rethrow;
    }
  }
}

extension on UserRow {
  User toEntity() => User(
    id: id,
    name: name,
    email: email,
    createdAt: createdAt.dateTime,
    updatedAt: updatedAt?.dateTime,
  );
}
