import 'package:orm/schema.dart';

// Table definitions for `package:orm`. This library is the single input of
// `make gen-orm`, which writes `database/app_database.db.dart` (typed client)
// and `database/app_database.snapshot.dart` (schema snapshot for migrations).
//
// Row classes are named `XxxRow` so they never clash with domain entities.
// Repositories map them to entities; nothing above repositories sees them.

/// `users` table.
@Table('users')
final class const UserRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  @Unique() required final String email,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,

  /// bcrypt hash — the plain password is never stored.
  @Column(name: 'password_hash') required final String passwordHash,

  /// `user` | `admin` (see `entities/role.dart`).
  @Column(defaultValue: 'user') required final String role,
});
