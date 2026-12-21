import 'package:play_with_relic/src/core/security/password_hasher.dart';

/// Instant, reversible "hash" for unit tests. Never use outside tests.
class FakePasswordHasher implements PasswordHasher {
  var verifyCalls = 0;

  @override
  String hash(String password) => 'hashed:$password';

  @override
  bool verify(String password, String hash) {
    verifyCalls++;
    return hash == 'hashed:$password';
  }
}
