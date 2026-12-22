import '../core/exceptions/app_exception.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/user_repository.dart';

/// A workspace = one admin + all of that admin's users. Shared by the
/// inbox and presence rules.
class Workspace {
  Workspace(this._admins, this._users);

  final AdminRepository _admins;
  final UserRepository _users;

  /// The admin who owns [account]'s workspace. A deleted account is 401.
  Future<int> orgOf(AccountRef account) async {
    switch (account.role) {
      case Role.admin:
        if (await _admins.findById(account.id) == null) throw _gone;
        return account.id;
      case Role.user:
        final user = await _users.findById(account.id);
        if (user == null) throw _gone;
        return user.adminId;
    }
  }

  /// Everyone in workspace [org]: its admin first, then its users by id.
  Future<List<Account>> members(int org) async {
    final admin = await _admins.findById(org);
    return [
      if (admin != null) AdminAccount(admin),
      for (final u in await _users.findAllByAdmin(org)) UserAccount(u),
    ];
  }

  /// [account] itself, or `null` if it was deleted.
  Future<Account?> find(AccountRef account) async => switch (account.role) {
    Role.admin => switch (await _admins.findById(account.id)) {
      final a? => AdminAccount(a),
      null => null,
    },
    Role.user => switch (await _users.findById(account.id)) {
      final u? => UserAccount(u),
      null => null,
    },
  };

  static const _gone = UnauthorizedException('Account no longer exists');
}

/// The [AccountRef] of [account].
AccountRef refOf(Account account) =>
    AccountRef(role: account.role, id: account.id);

/// Whether [account] may use the app (admins always; users unless
/// deactivated).
bool isActiveAccount(Account account) => switch (account) {
  AdminAccount() => true,
  UserAccount(:final user) => user.isActive,
};
