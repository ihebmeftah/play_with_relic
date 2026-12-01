import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/repositories/user_repository.dart';

/// In-memory [UserRepository] for fast unit tests of services (no DB).
class FakeUserRepository implements UserRepository {
  final _rows = <int, User>{};
  var _nextId = 1;

  @override
  Future<List<User>> findAll() async => _rows.values.toList();

  @override
  Future<User?> findById(int id) async => _rows[id];

  @override
  Future<User?> findByEmail(String email) async =>
      _rows.values.where((u) => u.email == email).firstOrNull;

  @override
  Future<User> create({required String name, required String email}) async {
    final user = User(
      id: _nextId++,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );
    return _rows[user.id] = user;
  }

  @override
  Future<User> update(User user) async => _rows[user.id] = user;

  @override
  Future<bool> delete(int id) async => _rows.remove(id) != null;
}
