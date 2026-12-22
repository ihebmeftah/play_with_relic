import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../dtos/auth/change_password_dto.dart';
import '../dtos/auth/update_profile_dto.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/user_repository.dart';
import 'avatar_storage.dart';
import 'email_rules.dart';
import 'session_service.dart';
import 'workspace.dart';

/// A stored profile photo, ready to serve.
typedef AvatarFile = ({List<int> bytes, ImageType type});

/// The caller's own account settings: name and email, password, profile
/// photo. Works the same for admins and users. Knows nothing about HTTP.
class ProfileService {
  ProfileService(
    this._admins,
    this._users,
    this._hasher,
    this._avatars, {
    required this._sessions,
  }) : _workspace = Workspace(_admins, _users);

  final AdminRepository _admins;
  final UserRepository _users;
  final PasswordHasher _hasher;
  final AvatarStorage _avatars;
  final SessionService _sessions;
  final Workspace _workspace;

  /// Largest accepted profile photo.
  static const maxAvatarBytes = 2 * 1024 * 1024;

  /// Renames [me] and/or changes their email (unique across admins and
  /// users: 409).
  Future<Account> updateProfile(AccountRef me, UpdateProfileDto dto) async {
    final account = await _load(me);
    final email = dto.email;
    if (email != null && email != account.email) {
      await ensureEmailFree(email, admins: _admins, users: _users);
    }
    return _save(
      account,
      name: dto.name ?? account.name,
      email: email ?? account.email,
      avatar: account.avatar,
    );
  }

  /// Checks [ChangePasswordDto.currentPassword], stores the new hash, and
  /// signs out every other session ([currentSessionId] stays): whoever
  /// knew the old password loses access. 422 on a wrong current password
  /// or an unchanged one.
  Future<void> changePassword(
    AccountRef me,
    int currentSessionId,
    ChangePasswordDto dto,
  ) async {
    final account = await _load(me);
    final hash = await _passwordHash(me);
    if (hash == null || !_hasher.verify(dto.currentPassword, hash)) {
      throw const ValidationException({
        'currentPassword': 'Current password is incorrect',
      });
    }
    if (dto.newPassword == dto.currentPassword) {
      throw const ValidationException({
        'newPassword': 'Must be different from the current password',
      });
    }
    await _save(
      account,
      name: account.name,
      email: account.email,
      avatar: account.avatar,
      passwordHash: _hasher.hash(dto.newPassword),
    );
    await _sessions.revokeOthers(me, currentSessionId);
  }

  /// Replaces [me]'s profile photo with [bytes] (PNG, JPEG, GIF or WebP,
  /// at most [maxAvatarBytes]; 422 otherwise).
  Future<Account> setAvatar(AccountRef me, List<int> bytes) async {
    if (bytes.length > maxAvatarBytes) {
      throw const ValidationException({'file': 'Must be 2 MB or smaller'});
    }
    final type = ImageType.sniff(bytes);
    if (type == null) {
      throw const ValidationException({
        'file': 'Must be a PNG, JPEG, WebP or GIF image',
      });
    }
    final account = await _load(me);
    final file = await _avatars.save(bytes, type);
    final Account saved;
    try {
      saved = await _save(
        account,
        name: account.name,
        email: account.email,
        avatar: file,
      );
    } catch (_) {
      await _avatars.delete(file);
      rethrow;
    }
    if (account.avatar case final old?) await _avatars.delete(old);
    return saved;
  }

  /// Removes [me]'s profile photo (fine if there is none).
  Future<Account> removeAvatar(AccountRef me) async {
    final account = await _load(me);
    final old = account.avatar;
    if (old == null) return account;
    final saved = await _save(
      account,
      name: account.name,
      email: account.email,
      avatar: null,
    );
    await _avatars.delete(old);
    return saved;
  }

  /// A stored photo by file name, or 404.
  Future<AvatarFile> avatar(String file) async {
    final type = ImageType.fromExtension(file.split('.').last);
    final bytes = type == null ? null : await _avatars.read(file);
    if (type == null || bytes == null) {
      throw const NotFoundException('Avatar not found');
    }
    return (bytes: bytes, type: type);
  }

  Future<Account> _load(AccountRef me) async =>
      await _workspace.find(me) ??
      (throw const UnauthorizedException('Account no longer exists'));

  Future<String?> _passwordHash(AccountRef me) => switch (me.role) {
    Role.admin => _admins.findPasswordHash(me.id),
    Role.user => _users.findPasswordHash(me.id),
  };

  Future<Account> _save(
    Account account, {
    required String name,
    required String email,
    required String? avatar,
    String? passwordHash,
  }) async {
    final now = DateTime.now();
    return switch (account) {
      AdminAccount(:final admin) => AdminAccount(
        await _admins.update(
          admin.copyWith(
            name: name,
            email: email,
            avatar: avatar,
            updatedAt: now,
          ),
          passwordHash: passwordHash,
        ),
      ),
      UserAccount(:final user) => UserAccount(
        await _users.update(
          user.copyWith(
            name: name,
            email: email,
            avatar: avatar,
            updatedAt: now,
          ),
          passwordHash: passwordHash,
        ),
      ),
    };
  }
}
