import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tokens persisted between visits.
class StoredTokens {
  const StoredTokens({
    required this.accessToken,
    required this.expiresAt,
    this.refreshToken,
  });

  final String accessToken;
  final DateTime expiresAt;

  /// Single-use token for `POST /auth/refresh`. `null` only for sessions
  /// saved before the API issued refresh tokens.
  final String? refreshToken;

  /// Treat tokens as expired slightly early so a request never leaves with
  /// a token that dies in flight.
  bool isExpired([DateTime? now]) => (now ?? DateTime.now()).isAfter(
    expiresAt.subtract(const Duration(seconds: 30)),
  );
}

/// The only place sensitive auth data is read or written.
///
/// Backed by [FlutterSecureStorage]: on web it encrypts values with
/// WebCrypto (AES-GCM) before writing them to localStorage. That protects
/// against casual inspection, not against script injection (XSS), so keep
/// the app free of untrusted HTML/JS.
class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';
  static const _expiresAtKey = 'auth.expires_at';

  // Decrypting on web is async and not free; every request reads the token,
  // so keep the last value in memory.
  StoredTokens? _cache;
  bool _loaded = false;

  /// The saved tokens. [reload] bypasses the in-memory copy: use it before
  /// a refresh, because another browser tab may have rotated the tokens.
  Future<StoredTokens?> read({bool reload = false}) async {
    if (_loaded && !reload) return _cache;
    try {
      final values = await _storage.readAll();
      final access = values[_accessKey];
      final expiresAt = DateTime.tryParse(values[_expiresAtKey] ?? '');
      _cache = (access == null || expiresAt == null)
          ? null
          : StoredTokens(
              accessToken: access,
              expiresAt: expiresAt,
              refreshToken: values[_refreshKey],
            );
    } on Exception {
      // Corrupt or undecryptable data (e.g. storage key rotated): start
      // fresh rather than locking the user out.
      await _storage.deleteAll();
      _cache = null;
    }
    _loaded = true;
    return _cache;
  }

  Future<void> save(StoredTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.accessToken);
    await _storage.write(
      key: _expiresAtKey,
      value: tokens.expiresAt.toUtc().toIso8601String(),
    );
    final refresh = tokens.refreshToken;
    if (refresh == null) {
      await _storage.delete(key: _refreshKey);
    } else {
      await _storage.write(key: _refreshKey, value: refresh);
    }
    _cache = tokens;
    _loaded = true;
  }

  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
      _storage.delete(key: _expiresAtKey),
    ]);
  }
}
