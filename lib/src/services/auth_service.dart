import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../core/security/refresh_token_codec.dart';
import '../core/security/token_service.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/auth/register_dto.dart';
import '../entities/account.dart';
import '../entities/admin.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/refresh_token_repository.dart';
import '../repositories/user_repository.dart';
import 'email_rules.dart';

/// A refresh token as handed to the client (only its hash is stored).
typedef IssuedRefreshToken = ({String token, Duration expiresIn});

/// An account with a fresh access token and a fresh refresh token.
typedef SignedIn = ({
  Account account,
  IssuedToken token,
  IssuedRefreshToken refresh,
});

/// Login, admin sign-up, token refresh, logout, "who am I", and the
/// first-admin bootstrap. Knows nothing about HTTP.
class AuthService {
  AuthService(
    this._admins,
    this._users,
    this._hasher,
    this._tokens, {
    required this._refreshTokens,
    required this._refreshCodec,
    required this._refreshTtl,
  });

  final AdminRepository _admins;
  final UserRepository _users;
  final PasswordHasher _hasher;
  final TokenService _tokens;
  final RefreshTokenRepository _refreshTokens;
  final RefreshTokenCodec _refreshCodec;
  final Duration _refreshTtl;

  static const _invalidRefresh = UnauthorizedException('Invalid refresh token');

  /// Hash checked when the email is unknown, so both failure paths take
  /// about the same time (no "does this email exist?" timing leak).
  late final String _dummyHash = _hasher.hash('timing-equalizer');

  static const _invalid = UnauthorizedException('Invalid email or password');

  static const _deactivated = ForbiddenException(
    'This account has been deactivated. Contact your admin.',
  );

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
    // Only after the password matched, so it reveals nothing to a guesser.
    if (credentials.account case UserAccount(:final user) when !user.isActive) {
      throw _deactivated;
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

  /// Swaps a refresh token for a new access + refresh token pair.
  /// The old refresh token is revoked (rotation): each one works once.
  /// 401 if it is unknown, already used/revoked, or expired.
  Future<SignedIn> refresh(String refreshToken) async {
    final stored = await _refreshTokens.findByHash(
      _refreshCodec.hash(refreshToken),
    );
    if (stored == null || stored.revokedAt != null) throw _invalidRefresh;
    if (stored.isExpired(DateTime.now())) {
      throw const UnauthorizedException('Refresh token expired');
    }
    // Atomic: if a concurrent refresh used it first, this one fails.
    if (!await _refreshTokens.revoke(stored.id)) throw _invalidRefresh;
    return _signIn(await _account(stored.role, stored.accountId));
  }

  /// Revokes a refresh token (server-side logout). Unknown or already
  /// revoked tokens are ignored, so logging out twice is fine.
  Future<void> logout(String refreshToken) async {
    final stored = await _refreshTokens.findByHash(
      _refreshCodec.hash(refreshToken),
    );
    if (stored != null) await _refreshTokens.revoke(stored.id);
  }

  /// The account behind a verified token (401 if it was deleted or
  /// deactivated since).
  Future<Account> me(AuthClaims claims) => _account(claims.role, claims.id);

  /// Per-request check behind `authenticate`: a token stays valid until it
  /// expires, so this ends access at once for an account that was deleted
  /// or deactivated since it was issued (401).
  Future<void> ensureActive(AuthClaims claims) async {
    await _account(claims.role, claims.id);
  }

  Future<Account> _account(Role role, int id) async {
    final Account? account = switch (role) {
      Role.admin => switch (await _admins.findById(id)) {
        final a? => AdminAccount(a),
        null => null,
      },
      Role.user => switch (await _users.findById(id)) {
        final u? => UserAccount(u),
        null => null,
      },
    };
    if (account == null) {
      throw const UnauthorizedException('Account no longer exists');
    }
    if (account case UserAccount(:final user) when !user.isActive) {
      throw const UnauthorizedException('Account deactivated');
    }
    return account;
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

  Future<SignedIn> _signIn(Account account) async {
    final refresh = _refreshCodec.generate();
    await _refreshTokens.create(
      tokenHash: _refreshCodec.hash(refresh),
      role: account.role,
      accountId: account.id,
      expiresAt: DateTime.now().add(_refreshTtl),
    );
    return (
      account: account,
      token: _tokens.issue(account),
      refresh: (token: refresh, expiresIn: _refreshTtl),
    );
  }
}
