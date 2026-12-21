import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../core/security/token_service.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/auth/register_dto.dart';
import '../entities/account.dart';
import '../entities/admin.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/user_repository.dart';
import 'email_rules.dart';

/// An account and a freshly signed token for it.
typedef SignedIn = ({Account account, IssuedToken token});

/// Login, admin sign-up, "who am I", and the first-admin bootstrap.
/// Knows nothing about HTTP.
class AuthService {
  AuthService(this._admins, this._users, this._hasher, this._tokens);

  final AdminRepository _admins;
  final UserRepository _users;
  final PasswordHasher _hasher;
  final TokenService _tokens;

  /// Hash checked when the email is unknown, so both failure paths take
  /// about the same time (no "does this email exist?" timing leak).
  late final String _dummyHash = _hasher.hash('timing-equalizer');

  static const _invalid = UnauthorizedException('Invalid email or password');

  /// Logs in an admin or a user (emails are unique across both tables).
  /// Returns the account and a signed access token, or throws 401.
  Future<SignedIn> login(LoginDto dto) async {
    final ({Account account, String passwordHash})? credentials =
        switch (await _admins.findCredentialsByEmail(dto.email)) {
          final a? => (
            account: AdminAccount(a.admin),
            passwordHash: a.passwordHash,
          ),
          null => switch (await _users.findCredentialsByEmail(dto.email)) {
            final u? => (
              account: UserAccount(u.user),
              passwordHash: u.passwordHash,
            ),
            null => null,
          },
        };
    if (credentials == null) {
      _hasher.verify(dto.password, _dummyHash);
      throw _invalid;
    }
    if (!_hasher.verify(dto.password, credentials.passwordHash)) {
      throw _invalid;
    }
    return _signIn(credentials.account);
  }

  /// Public sign-up: creates an admin and signs them in. 409 if the email
  /// is taken by an admin or a user.
  Future<SignedIn> registerAdmin(RegisterDto dto) async {
    await ensureEmailFree(dto.email, admins: _admins, users: _users);
    final admin = await _admins.create(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
    );
    return _signIn(AdminAccount(admin));
  }

  /// The account behind a verified token (401 if it was deleted since).
  Future<Account> me(AuthClaims claims) async {
    final Account? account = switch (claims.role) {
      Role.admin => switch (await _admins.findById(claims.id)) {
        final a? => AdminAccount(a),
        null => null,
      },
      Role.user => switch (await _users.findById(claims.id)) {
        final u? => UserAccount(u),
        null => null,
      },
    };
    return account ??
        (throw const UnauthorizedException('Account no longer exists'));
  }

  /// Creates the first admin if there is none yet. Returns it, or `null`
  /// if an admin already existed. 409 if [email] belongs to a user.
  Future<Admin?> ensureAdmin({
    required String email,
    required String password,
    required String name,
  }) async {
    if (await _admins.count() > 0) return null;
    final normalized = email.trim().toLowerCase();
    await ensureEmailFree(normalized, admins: _admins, users: _users);
    return _admins.create(
      name: name,
      email: normalized,
      passwordHash: _hasher.hash(password),
    );
  }

  SignedIn _signIn(Account account) =>
      (account: account, token: _tokens.issue(account));
}
