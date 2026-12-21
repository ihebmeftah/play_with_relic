import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Creates opaque refresh tokens and the hash stored for them.
/// Services depend on this interface.
abstract interface class RefreshTokenCodec {
  /// A new random token (given to the client once, never stored).
  String generate();

  /// Deterministic hash used to store and look the token up.
  String hash(String token);
}

/// 256 random bits (base64url) from a CSPRNG; stored as SHA-256 hex.
/// A fast hash is fine here (unlike passwords): the input is random, so it
/// cannot be brute-forced, and lookups need a deterministic value.
class SecureRefreshTokenCodec implements RefreshTokenCodec {
  SecureRefreshTokenCodec([Random? random])
    : _random = random ?? Random.secure();

  final Random _random;

  @override
  String generate() => base64Url
      .encode(List<int>.generate(32, (_) => _random.nextInt(256)))
      .replaceAll('=', '');

  @override
  String hash(String token) => sha256.convert(utf8.encode(token)).toString();
}
