import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../core/security/token_service.dart';
import '../dtos/auth/login_dto.dart';
import '../dtos/auth/register_dto.dart';
import '../entities/role.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Login, "who am I", and the first-admin bootstrap. Knows nothing about HTTP.
class AuthService {
  AuthService(this._repository, this._hasher, this._tokens);

  final UserRepository _repository;
  final PasswordHasher _hasher;
  final TokenService _tokens;

  /// Hash checked when the email is unknown, so both failure paths take
  /// about the same time (no "does this email exist?" timing leak).
  late final String _dummyHash = _hasher.hash('timing-equalizer');

  static const _invalid = UnauthorizedException('Invalid email or password');

  /// Returns the user and a signed access token, or throws 401.
  Future<({User user, IssuedToken token})> login(LoginDto dto) async {
    final credentials = await _repository.findCredentialsByEmail(dto.email);
    if (credentials == null) {
      _hasher.verify(dto.password, _dummyHash);
      throw _invalid;
    }
    if (!_hasher.verify(dto.password, credentials.passwordHash)) {
      throw _invalid;
    }
    return (user: credentials.user, token: _tokens.issue(credentials.user));
  }

  /// Register a new user (admin only). Throws 409 if the email is already taken
  Future<({User user, IssuedToken token})> registerAdmin(
    RegisterDto dto,
  ) async {
    final existing = await _repository.findByEmail(dto.email);
    if (existing != null) {
      throw ConflictException('Email ${dto.email} is already taken');
    }
    final user = await _repository.createAdminOnly(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
    );
    return (user: user, token: _tokens.issue(user));
  }

  /// The user behind a verified token (401 if they were deleted since).
  Future<User> me(AuthClaims claims) async =>
      await _repository.findById(claims.userId) ??
      (throw const UnauthorizedException('User no longer exists'));

  /// Creates the first admin if there is none yet. If [email] already
  /// belongs to a user, that user is promoted instead (password unchanged).
  /// Returns the created/promoted admin, or `null` if one already existed.
  Future<User?> ensureAdmin({
    required String email,
    required String password,
    required String name,
  }) async {
    if (await _repository.countByRole(Role.admin) > 0) return null;
    final normalized = email.trim().toLowerCase();
    final existing = await _repository.findByEmail(normalized);
    if (existing != null) {
      return _repository.update(
        existing.copyWith(role: Role.admin, updatedAt: DateTime.now()),
      );
    }
    return _repository.create(
      name: name,
      email: normalized,
      passwordHash: _hasher.hash(password),
      role: Role.admin,
    );
  }
}
