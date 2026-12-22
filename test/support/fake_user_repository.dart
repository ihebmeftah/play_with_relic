import 'package:play_with_relic/src/entities/page.dart';
import 'package:play_with_relic/src/entities/permission.dart';
import 'package:play_with_relic/src/entities/user.dart';
import 'package:play_with_relic/src/repositories/user_repository.dart';

/// In-memory [UserRepository] for fast unit tests of services (no DB).
class FakeUserRepository implements UserRepository {
  final _rows = <int, User>{};
  final _hashes = <int, String>{};
  var _nextId = 1;

  /// Test helper: the stored hash of a user.
  String? hashOf(int id) => _hashes[id];

  /// Test helper: every stored user.
  Iterable<User> get all => _rows.values;

  /// Test helper: mimics `ON DELETE SET NULL` of `users.department_id`.
  void clearDepartment(int departmentId) {
    for (final u in _rows.values.toList()) {
      if (u.departmentId == departmentId) {
        _rows[u.id] = u.copyWith(departmentId: null);
      }
    }
  }

  @override
  Future<Page<User>> findPageByAdmin(
    int adminId,
    PageRequest request, {
    int? departmentId,
  }) async {
    final matching = _rows.values
        .where(
          (u) =>
              u.adminId == adminId &&
              (departmentId == null || u.departmentId == departmentId),
        )
        .toList();
    return Page(
      items: matching
          .skip((request.page - 1) * request.pageSize)
          .take(request.pageSize)
          .toList(),
      total: matching.length,
      page: request.page,
      pageSize: request.pageSize,
    );
  }

  @override
  Future<User?> findById(int id) async => _rows[id];

  @override
  Future<List<User>> findAllByAdmin(int adminId) async =>
      _rows.values.where((u) => u.adminId == adminId).toList()
        ..sort((a, b) => a.id.compareTo(b.id));

  @override
  Future<List<User>> findByIds(Iterable<int> ids) async => [
    for (final id in ids.toSet()) ?_rows[id],
  ];

  @override
  Future<User?> findByEmail(String email) async =>
      _rows.values.where((u) => u.email == email).firstOrNull;

  @override
  Future<UserCredentials?> findCredentialsByEmail(String email) async {
    final user = await findByEmail(email);
    return user == null ? null : (user: user, passwordHash: _hashes[user.id]!);
  }

  @override
  Future<String?> findPasswordHash(int id) async => _hashes[id];

  @override
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    Set<Permission> permissions = Permission.defaults,
  }) async {
    final user = User(
      id: _nextId++,
      name: name,
      email: email,
      adminId: adminId,
      departmentId: departmentId,
      permissions: permissions,
      createdAt: DateTime.now(),
    );
    _hashes[user.id] = passwordHash;
    return _rows[user.id] = user;
  }

  @override
  Future<User> update(User user, {String? passwordHash}) async {
    if (passwordHash != null) _hashes[user.id] = passwordHash;
    return _rows[user.id] = user;
  }

  @override
  Future<void> touchLastSeen(int id, DateTime at) async {
    final user = _rows[id];
    if (user != null) _rows[id] = user.copyWith(lastSeenAt: at);
  }

  @override
  Future<bool> delete(int id) async {
    _hashes.remove(id);
    return _rows.remove(id) != null;
  }
}
