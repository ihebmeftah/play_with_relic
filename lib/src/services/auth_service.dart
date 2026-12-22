import '../core/cache/rate_limiter.dart';
import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../core/security/refresh_token_codec.dart';
import '../core/security/token_service.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/auth/register_dto.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/admin.dart';
import '../entities/device.dart';
import '../entities/realtime_event.dart';
import '../entities/role.dart';
import '../entities/session.dart';
import '../repositories/admin_repository.dart';
import '../repositories/refresh_token_repository.dart';
import '../repositories/session_repository.dart';
import '../repositories/user_repository.dart';
import 'email_rules.dart';
import 'geo_locator.dart';
import 'realtime.dart';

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
///
/// Every sign-in opens a [Session] (one per browser/device, with its user
/// agent, IP and location). Refresh tokens rotate inside it and access
/// tokens carry its id, so ending a session cuts that device off at the
/// next request ([ensureActive]).
class AuthService {
  AuthService(
    this._admins,
    this._users,
    this._hasher,
    this._tokens, {
    required this._refreshTokens,
    required this._sessions,
    required this._refreshCodec,
    required this._refreshTtl,
    this._geo = const LocalOnlyGeoLocator(),
    this._publisher = const NoopRealtimePublisher(),
    this._limiter,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  /// Failed logins allowed per email before it is locked (429) for the
  /// rest of the window. Counted only with a [RateLimiter].
  static const failedLogins = (limit: 5, window: Duration(minutes: 15));

  final AdminRepository _admins;
  final UserRepository _users;
  final PasswordHasher _hasher;
  final TokenService _tokens;
  final RefreshTokenRepository _refreshTokens;
  final SessionRepository _sessions;
  final RateLimiter? _limiter;
  final RefreshTokenCodec _refreshCodec;
  final Duration _refreshTtl;
  final GeoLocator _geo;
  final RealtimePublisher _publisher;
  final DateTime Function() _now;

  /// `lastActiveAt` is saved at most this often per session.
  static const activityResolution = Duration(minutes: 1);

  /// A slow location lookup never holds a sign-in longer than this.
  static const _geoTimeout = Duration(milliseconds: 1500);

  static const _sessionEnded = SessionEndedException();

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
  Future<SignedIn> login(LoginDto dto, {ClientInfo? client}) async {
    final bucket = 'login:email:${dto.email}';
    // Locked after too many failures, even with the right password, so
    // guessing can't continue in the background.
    await _limiter?.check(bucket, failedLogins);
    try {
      final signedIn = await _login(dto, client);
      await _limiter?.reset(bucket);
      return signedIn;
    } on UnauthorizedException {
      await _limiter?.hit(bucket, failedLogins);
      rethrow;
    }
  }

  Future<SignedIn> _login(LoginDto dto, ClientInfo? client) async {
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
    return _signIn(credentials.account, client);
  }

  /// Public sign-up: creates an admin and signs them in. 409 if the email
  /// is taken by an admin or a user.
  Future<SignedIn> registerAdmin(RegisterDto dto, {ClientInfo? client}) async {
    await ensureEmailFree(dto.email, admins: _admins, users: _users);
    final admin = await _admins.create(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
    );
    return _signIn(AdminAccount(admin), client);
  }

  /// Swaps a refresh token for a new access + refresh token pair.
  /// The old refresh token is revoked (rotation): each one works once.
  /// The new pair stays in the same session, whose activity, IP and user
  /// agent are updated. 401 if the token is unknown, already used/revoked,
  /// expired, or its session was ended.
  Future<SignedIn> refresh(String refreshToken, {ClientInfo? client}) async {
    final stored = await _refreshTokens.findByHash(
      _refreshCodec.hash(refreshToken),
    );
    if (stored == null || stored.revokedAt != null) throw _invalidRefresh;
    final now = _now();
    if (stored.isExpired(now)) {
      throw const UnauthorizedException('Refresh token expired');
    }
    final session = await _sessions.findById(stored.sessionId);
    if (session == null || session.revokedAt != null) throw _sessionEnded;
    // Atomic: if a concurrent refresh used it first, this one fails.
    if (!await _refreshTokens.revoke(stored.id)) throw _invalidRefresh;
    final account = await _account(stored.role, stored.accountId);

    final ip = client?.ipAddress ?? session.ipAddress;
    final updated = session.copyWith(
      lastActiveAt: now,
      expiresAt: now.add(_refreshTtl),
      userAgent: client?.userAgent ?? session.userAgent,
      ipAddress: ip,
      location: ip != null && ip != session.ipAddress
          ? await _locate(ip)
          : session.location,
    );
    await _sessions.update(updated);
    return _issue(account, updated);
  }

  /// Ends the session of [refreshToken] (server-side logout). Unknown or
  /// already revoked tokens are ignored, so logging out twice is fine.
  Future<void> logout(String refreshToken) async {
    final stored = await _refreshTokens.findByHash(
      _refreshCodec.hash(refreshToken),
    );
    if (stored == null) return;
    await _refreshTokens.revoke(stored.id);
    if (await _sessions.revoke(stored.sessionId)) {
      _publisher.publish(
        SessionsChanged(stored.account, reason: SessionsChangeReason.revoked),
      );
    }
  }

  /// The account behind a verified token (401 if it was deleted or
  /// deactivated since).
  Future<Account> me(AuthClaims claims) => _account(claims.role, claims.id);

  /// Per-request check behind `authenticate`: a token stays valid until it
  /// expires, so this ends access at once for an account that was deleted
  /// or deactivated since it was issued, or whose session was ended (signed
  /// out from another device, password changed): 401. Also records the
  /// session's activity (at most once per [activityResolution]). Returns
  /// the account (with its permissions).
  Future<Account> ensureActive(AuthClaims claims) async {
    final sessionId = claims.sessionId;
    if (sessionId == null) throw _sessionEnded; // token from before sessions
    final session = await _sessions.findById(sessionId);
    final now = _now();
    if (session == null ||
        session.account != AccountRef(role: claims.role, id: claims.id) ||
        !session.isActiveAt(now)) {
      throw _sessionEnded;
    }
    final account = await _account(claims.role, claims.id);
    if (now.difference(session.lastActiveAt) >= activityResolution) {
      await _sessions.update(session.copyWith(lastActiveAt: now));
    }
    return account;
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

  /// Opens a new session for [account] and issues its first token pair.
  /// The account's other devices hear about it.
  Future<SignedIn> _signIn(Account account, ClientInfo? client) async {
    final ip = client?.ipAddress;
    var session = await _sessions.create(
      account: account.ref,
      userAgent: client?.userAgent,
      ipAddress: ip,
      expiresAt: _now().add(_refreshTtl),
    );
    if (ip != null) {
      final location = await _locate(ip);
      if (location != null) {
        session = session.copyWith(location: location);
        await _sessions.update(session);
      }
    }
    final signedIn = await _issue(account, session);
    _publisher.publish(
      SessionsChanged(
        account.ref,
        reason: SessionsChangeReason.created,
        device: DeviceInfo.fromUserAgent(session.userAgent).label,
        location: session.location,
      ),
    );
    return signedIn;
  }

  /// A fresh access + refresh token pair inside [session].
  Future<SignedIn> _issue(Account account, Session session) async {
    final refresh = _refreshCodec.generate();
    await _refreshTokens.create(
      tokenHash: _refreshCodec.hash(refresh),
      role: account.role,
      accountId: account.id,
      sessionId: session.id,
      expiresAt: session.expiresAt,
    );
    return (
      account: account,
      token: _tokens.issue(account, sessionId: session.id),
      refresh: (token: refresh, expiresIn: _refreshTtl),
    );
  }

  Future<String?> _locate(String ip) =>
      _geo.locate(ip).timeout(_geoTimeout, onTimeout: () => null);
}
