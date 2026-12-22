import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/entities/admin.dart';
import 'package:play_with_relic/src/repositories/admin_repository.dart';

/// In-memory [AdminRepository] for fast unit tests of services (no DB).
class FakeAdminRepository implements AdminRepository {
  final _rows = <int, Admin>{};
  final _hashes = <int, String>{};
  var _nextId = 1;

  /// Test helper: the stored hash of an admin.
  String? hashOf(int id) => _hashes[id];

  /// Test helper: removes an admin (there is no delete endpoint).
  void remove(int id) {
    _rows.remove(id);
    _hashes.remove(id);
  }

  @override
  Future<Admin?> findById(int id) async => _rows[id];

  @override
  Future<Admin?> findByEmail(String email) async =>
      _rows.values.where((a) => a.email == email).firstOrNull;

  @override
  Future<AdminCredentials?> findCredentialsByEmail(String email) async {
    final admin = await findByEmail(email);
    return admin == null
        ? null
        : (admin: admin, passwordHash: _hashes[admin.id]!);
  }

  @override
  Future<String?> findPasswordHash(int id) async => _hashes[id];

  @override
  Future<int> count() async => _rows.length;

  @override
  Future<Admin> update(Admin admin, {String? passwordHash}) async {
    if (!_rows.containsKey(admin.id)) {
      throw NotFoundException('Admin ${admin.id} not found');
    }
    if (_rows.values.any((a) => a.email == admin.email && a.id != admin.id)) {
      throw const ConflictException('Email is already in use');
    }
    if (passwordHash != null) _hashes[admin.id] = passwordHash;
    return _rows[admin.id] = admin;
  }

  @override
  Future<Admin> create({
    required String name,
    required String email,
    required String passwordHash,
  }) async {
    final admin = Admin(
      id: _nextId++,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );
    _hashes[admin.id] = passwordHash;
    return _rows[admin.id] = admin;
  }
}
