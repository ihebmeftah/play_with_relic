import '../core/exceptions/app_exception.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/user/update_user_dto.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Business logic for users. Knows nothing about HTTP.
class UserService {
  UserService(this._repository);

  final UserRepository _repository;

  Future<List<User>> list() => _repository.findAll();

  Future<User> getById(int id) async =>
      await _repository.findById(id) ??
      (throw NotFoundException('User $id not found'));

  Future<User> create(CreateUserDto dto) async {
    if (await _repository.findByEmail(dto.email) != null) {
      throw ConflictException('Email ${dto.email} is already in use');
    }
    return _repository.create(name: dto.name, email: dto.email);
  }

  Future<User> update(int id, UpdateUserDto dto) async {
    final existing = await getById(id);
    if (dto.email != null && dto.email != existing.email) {
      final other = await _repository.findByEmail(dto.email!);
      if (other != null) {
        throw ConflictException('Email ${dto.email} is already in use');
      }
    }
    return _repository.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        email: dto.email ?? existing.email,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> delete(int id) async {
    if (!await _repository.delete(id)) {
      throw NotFoundException('User $id not found');
    }
  }
}
