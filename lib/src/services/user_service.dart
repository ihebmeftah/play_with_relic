import '../core/exceptions/app_exception.dart';
import '../core/security/password_hasher.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../entities/role.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Business logic for users. Knows nothing about HTTP.
class UserService {
  UserService(this._repository, this._hasher);

  final UserRepository _repository;
  final PasswordHasher _hasher;

  Future<List<User>> list() => _repository.findAll();

  Future<User> getById(int id) async =>
      await _repository.findById(id) ??
      (throw NotFoundException('User $id not found'));

  Future<User> create(CreateUserDto dto) async {
    await _ensureEmailFree(dto.email);
    return _repository.create(
      name: dto.name,
      email: dto.email,
      passwordHash: _hasher.hash(dto.password),
      role: dto.role,
    );
  }

  Future<User> update(int id, UpdateUserDto dto) async {
    final existing = await getById(id);
    if (dto.email != null && dto.email != existing.email) {
      await _ensureEmailFree(dto.email!);
    }
    if (existing.role == Role.admin && dto.role == Role.user) {
      await _ensureNotLastAdmin();
    }
    return _repository.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        email: dto.email ?? existing.email,
        role: dto.role ?? existing.role,
        updatedAt: DateTime.now(),
      ),
      passwordHash: dto.password == null ? null : _hasher.hash(dto.password!),
    );
  }

  Future<void> delete(int id) async {
    final existing = await getById(id);
    if (existing.role == Role.admin) await _ensureNotLastAdmin();
    if (!await _repository.delete(id)) {
      throw NotFoundException('User $id not found');
    }
  }

  Future<void> _ensureEmailFree(String email) async {
    if (await _repository.findByEmail(email) != null) {
      throw ConflictException('Email $email is already in use');
    }
  }

  /// Without an admin nobody could manage users any more.
  Future<void> _ensureNotLastAdmin() async {
    if (await _repository.countByRole(Role.admin) <= 1) {
      throw const ConflictException('Cannot remove the last admin');
    }
  }
}
