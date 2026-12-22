import 'dart:convert';

import '../../core/cache/cache_versions.dart';
import '../../core/cache/key_value_store.dart';
import '../../entities/admin.dart';
import '../../entities/page.dart';
import '../../entities/permission.dart';
import '../../entities/user.dart';
import '../admin_repository.dart';
import '../user_repository.dart';

/// [UserRepository] decorator. Every write drops the user's cached copy
/// (`auth:user:<id>`, read by the per-request auth check) and bumps the
/// workspace's [CacheVersions] (dashboards). With [cacheReads], [findById]
/// is served from the cache for [ttl]: give that instance to the auth
/// check only, since a few columns change without going through this
/// class (a deleted department clears `department_id` in the database).
class CachedUserRepository implements UserRepository {
  CachedUserRepository(
    this._inner,
    this._store, {
    this.cacheReads = false,
    this.ttl = const Duration(seconds: 30),
  }) : _versions = CacheVersions(_store);

  final UserRepository _inner;
  final KeyValueStore _store;
  final CacheVersions _versions;
  final bool cacheReads;
  final Duration ttl;

  static String key(int id) => 'auth:user:$id';

  /// The same repository, with [findById] cached (see the class doc).
  CachedUserRepository withCachedReads() =>
      CachedUserRepository(_inner, _store, cacheReads: true, ttl: ttl);

  @override
  Future<User?> findById(int id) async {
    if (!cacheReads) return _inner.findById(id);
    final cached = await _store.get(key(id));
    final hit = cached == null ? null : _decodeUser(cached);
    if (hit != null) return hit;
    final user = await _inner.findById(id);
    if (user != null) await _store.set(key(id), _encodeUser(user), ttl: ttl);
    return user;
  }

  @override
  Future<Page<User>> findPageByAdmin(
    int adminId,
    PageRequest request, {
    int? departmentId,
  }) => _inner.findPageByAdmin(adminId, request, departmentId: departmentId);

  @override
  Future<List<User>> findAllByAdmin(int adminId) =>
      _inner.findAllByAdmin(adminId);

  @override
  Future<List<User>> findByIds(Iterable<int> ids) => _inner.findByIds(ids);

  @override
  Future<User?> findByEmail(String email) => _inner.findByEmail(email);

  @override
  Future<UserCredentials?> findCredentialsByEmail(String email) =>
      _inner.findCredentialsByEmail(email);

  @override
  Future<String?> findPasswordHash(int id) => _inner.findPasswordHash(id);

  @override
  Future<User> create({
    required String name,
    required String email,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    Set<Permission> permissions = Permission.defaults,
  }) async {
    final user = await _inner.create(
      name: name,
      email: email,
      passwordHash: passwordHash,
      adminId: adminId,
      departmentId: departmentId,
      permissions: permissions,
    );
    await _versions.bump(CacheVersions.workspace(adminId));
    return user;
  }

  @override
  Future<User> update(User user, {String? passwordHash}) async {
    await _store.delete([key(user.id)]);
    final saved = await _inner.update(user, passwordHash: passwordHash);
    await _store.delete([key(user.id)]);
    await _versions.bump(CacheVersions.workspace(saved.adminId));
    return saved;
  }

  @override
  Future<void> touchLastSeen(int id, DateTime at) async {
    await _inner.touchLastSeen(id, at);
    await _store.delete([key(id)]);
  }

  @override
  Future<bool> delete(int id) async {
    final user = await _inner.findById(id);
    await _store.delete([key(id)]);
    final deleted = await _inner.delete(id);
    await _store.delete([key(id)]);
    if (user != null) {
      await _versions.bump(CacheVersions.workspace(user.adminId));
    }
    return deleted;
  }

  static String _encodeUser(User u) => jsonEncode({
    'id': u.id,
    'name': u.name,
    'email': u.email,
    'adminId': u.adminId,
    'departmentId': u.departmentId,
    'createdAt': u.createdAt.toUtc().toIso8601String(),
    'updatedAt': u.updatedAt?.toUtc().toIso8601String(),
    'isActive': u.isActive,
    'lastSeenAt': u.lastSeenAt?.toUtc().toIso8601String(),
    'avatar': u.avatar,
    'permissions': Permission.encode(u.permissions),
  });

  static User? _decodeUser(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      return User(
        id: m['id']! as int,
        name: m['name']! as String,
        email: m['email']! as String,
        adminId: m['adminId']! as int,
        departmentId: m['departmentId'] as int?,
        createdAt: DateTime.parse(m['createdAt']! as String),
        updatedAt: _time(m['updatedAt']),
        isActive: m['isActive']! as bool,
        lastSeenAt: _time(m['lastSeenAt']),
        avatar: m['avatar'] as String?,
        permissions: Permission.decode(m['permissions']! as String),
      );
    } catch (_) {
      return null; // unreadable: treated as a miss
    }
  }
}

/// [AdminRepository] decorator: same idea as [CachedUserRepository]
/// (`auth:admin:<id>`).
class CachedAdminRepository implements AdminRepository {
  CachedAdminRepository(
    this._inner,
    this._store, {
    this.cacheReads = false,
    this.ttl = const Duration(seconds: 30),
  });

  final AdminRepository _inner;
  final KeyValueStore _store;
  final bool cacheReads;
  final Duration ttl;

  static String key(int id) => 'auth:admin:$id';

  CachedAdminRepository withCachedReads() =>
      CachedAdminRepository(_inner, _store, cacheReads: true, ttl: ttl);

  @override
  Future<Admin?> findById(int id) async {
    if (!cacheReads) return _inner.findById(id);
    final cached = await _store.get(key(id));
    final hit = cached == null ? null : _decodeAdmin(cached);
    if (hit != null) return hit;
    final admin = await _inner.findById(id);
    if (admin != null) {
      await _store.set(key(id), _encodeAdmin(admin), ttl: ttl);
    }
    return admin;
  }

  @override
  Future<Admin?> findByEmail(String email) => _inner.findByEmail(email);

  @override
  Future<AdminCredentials?> findCredentialsByEmail(String email) =>
      _inner.findCredentialsByEmail(email);

  @override
  Future<String?> findPasswordHash(int id) => _inner.findPasswordHash(id);

  @override
  Future<int> count() => _inner.count();

  @override
  Future<Admin> create({
    required String name,
    required String email,
    required String passwordHash,
  }) => _inner.create(name: name, email: email, passwordHash: passwordHash);

  @override
  Future<Admin> update(Admin admin, {String? passwordHash}) async {
    await _store.delete([key(admin.id)]);
    final saved = await _inner.update(admin, passwordHash: passwordHash);
    await _store.delete([key(admin.id)]);
    return saved;
  }

  static String _encodeAdmin(Admin a) => jsonEncode({
    'id': a.id,
    'name': a.name,
    'email': a.email,
    'createdAt': a.createdAt.toUtc().toIso8601String(),
    'updatedAt': a.updatedAt?.toUtc().toIso8601String(),
    'avatar': a.avatar,
  });

  static Admin? _decodeAdmin(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      return Admin(
        id: m['id']! as int,
        name: m['name']! as String,
        email: m['email']! as String,
        createdAt: DateTime.parse(m['createdAt']! as String),
        updatedAt: _time(m['updatedAt']),
        avatar: m['avatar'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

DateTime? _time(Object? v) => v == null ? null : DateTime.parse(v as String);
