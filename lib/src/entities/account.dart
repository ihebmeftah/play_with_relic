import 'account_ref.dart';
import 'admin.dart';
import 'permission.dart';
import 'role.dart';
import 'user.dart';

/// Whoever can log in: an [Admin] or a [User]. Used by auth (login, tokens,
/// "who am I"); the [role] says which table the account lives in.
sealed class Account {
  const Account();

  int get id;
  String get name;
  String get email;
  Role get role;
  DateTime get createdAt;
  DateTime? get updatedAt;

  /// Profile photo file name in the avatar storage. `null` = none.
  String? get avatar;

  /// What it may do: every [Permission] for an admin.
  Set<Permission> get permissions;

  /// The admin whose workspace this account works in (itself for an admin).
  int get orgId;

  /// Whether it may do [p] (admins may do everything).
  bool can(Permission p) => permissions.contains(p);

  /// This account as a [role] + [id] reference.
  AccountRef get ref => AccountRef(role: role, id: id);
}

final class AdminAccount extends Account {
  const AdminAccount(this.admin);

  final Admin admin;

  @override
  int get id => admin.id;
  @override
  String get name => admin.name;
  @override
  String get email => admin.email;
  @override
  Role get role => Role.admin;
  @override
  DateTime get createdAt => admin.createdAt;
  @override
  DateTime? get updatedAt => admin.updatedAt;
  @override
  String? get avatar => admin.avatar;
  @override
  Set<Permission> get permissions => Permission.values.toSet();
  @override
  int get orgId => admin.id;
}

final class UserAccount extends Account {
  const UserAccount(this.user);

  final User user;

  @override
  int get id => user.id;
  @override
  String get name => user.name;
  @override
  String get email => user.email;
  @override
  Role get role => Role.user;
  @override
  DateTime get createdAt => user.createdAt;
  @override
  DateTime? get updatedAt => user.updatedAt;
  @override
  String? get avatar => user.avatar;
  @override
  Set<Permission> get permissions => user.permissions;
  @override
  int get orgId => user.adminId;
}

/// Whether [account] may use the app (admins always; users unless
/// deactivated).
bool isActiveAccount(Account account) => switch (account) {
  AdminAccount() => true,
  UserAccount(:final user) => user.isActive,
};
