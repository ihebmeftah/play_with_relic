import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/repositories/user_repository.dart';

/// In-memory [UserRepository] for fast unit tests of services (no DB).
class FakeUserRepository implements UserRepository {
  final _rows = <int, User>{};
  final _hashes = <int, String>{};
  var _nextId = 1;

  /// Test helper: the stored hash of a user.
  String? hashOf(int id) => _hashes[id];

  @override
  Future<List<User>> findAll() async => _rows.values.toList();

  @override
  Future<User?> findById(int id) async => _rows[id];

  @override
  Future<User?> findByEmail(String email) async =>
      _rows.values.where((u) => u.email == email).firstOrNull;

  @override
  Future<UserCredentials?> findCredentialsByEmail(String email) async {
    final user = await findByEmail(email);
    return user == null ? null : (user: user, passwordHash: _hashes[user.id]!);
  }

  @override
  Future<int> countByRole(Role role) async =>
      _rows.values.where((u) => u.role == role).length;

  @override
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required Role role,
  }) async {
    final user = User(
      id: _nextId++,
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
    );
    _hashes[user.id] = passwordHash;
    return _rows[user.id] = user;
  }

  @override
  Future<User> createAdminOnly({
    required String name,
    required String email,
    required String passwordHash,
  }) async {
    return await create(
      name: name,
      email: email,
      passwordHash: passwordHash,
      role: Role.admin,
    );
  }

  @override
  Future<User> update(User user, {String? passwordHash}) async {
    if (passwordHash != null) _hashes[user.id] = passwordHash;
    return _rows[user.id] = user;
  }

  @override
  Future<bool> delete(int id) async {
    _hashes.remove(id);
    return _rows.remove(id) != null;
  }
}
