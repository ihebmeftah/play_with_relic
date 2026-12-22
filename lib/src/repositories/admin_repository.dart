import 'package:orm/postgres.dart' show UniqueViolationException;
import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/admin.dart';
import '../models/models.dart';

/// An admin together with their password hash — only for login checks.
typedef AdminCredentials = ({Admin admin, String passwordHash});

/// Data-access contract for admins.
abstract interface class AdminRepository {
  Future<Admin?> findById(int id);
  Future<Admin?> findByEmail(String email);
  Future<AdminCredentials?> findCredentialsByEmail(String email);

  /// The password hash of admin [id] (password change), or `null`.
  Future<String?> findPasswordHash(int id);
  Future<int> count();
  Future<Admin> create({
    required String name,
    required String email,
    required String passwordHash,
  });

  /// Saves name, email, avatar and `updatedAt` (and the hash when given).
  /// 409 if the email is taken, 404 if the admin is gone.
  Future<Admin> update(Admin admin, {String? passwordHash});
}

/// PostgreSQL implementation using `package:orm`.
class OrmAdminRepository implements AdminRepository {
  OrmAdminRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Admin?> findById(int id) async =>
      (await _db.admins.get(id))?.toEntity();

  @override
  Future<Admin?> findByEmail(String email) async =>
      (await _rowByEmail(email))?.toEntity();

  @override
  Future<AdminCredentials?> findCredentialsByEmail(String email) async {
    final row = await _rowByEmail(email);
    return row == null
        ? null
        : (admin: row.toEntity(), passwordHash: row.passwordHash);
  }

  @override
  Future<String?> findPasswordHash(int id) async =>
      (await _db.admins.get(id))?.passwordHash;

  @override
  Future<int> count() => _db.admins.count();

  @override
  Future<Admin> create({
    required String name,
    required String email,
    required String passwordHash,
  }) async {
    try {
      // orm has no `DEFAULT now()`: timestamps are set by the application.
      final row = await _db.admins.create(
        name: name,
        email: email,
        passwordHash: passwordHash,
        createdAt: DateTime.now(),
      );
      return row.toEntity();
    } on UniqueViolationException {
      throw const ConflictException('Email is already in use');
    }
  }

  @override
  Future<Admin> update(Admin admin, {String? passwordHash}) async {
    try {
      final updatedAt = admin.updatedAt ?? DateTime.now();
      // Generated `update` treats an omitted argument as "unchanged".
      final row = passwordHash == null
          ? await _db.admins.update(
              admin.id,
              name: admin.name,
              email: admin.email,
              avatar: admin.avatar,
              updatedAt: updatedAt,
            )
          : await _db.admins.update(
              admin.id,
              name: admin.name,
              email: admin.email,
              avatar: admin.avatar,
              updatedAt: updatedAt,
              passwordHash: passwordHash,
            );
      if (row == null) throw NotFoundException('Admin ${admin.id} not found');
      return row.toEntity();
    } on UniqueViolationException {
      throw const ConflictException('Email is already in use');
    }
  }

  Future<AdminRow?> _rowByEmail(String email) async {
    final rows = await _db.admins.where(email: eq(email)).limit(1).all();
    return rows.isEmpty ? null : rows.single;
  }
}

extension on AdminRow {
  Admin toEntity() => Admin(
    id: id,
    name: name,
    email: email,
    createdAt: createdAt,
    updatedAt: updatedAt,
    avatar: avatar,
  );
}
