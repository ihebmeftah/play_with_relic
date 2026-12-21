import 'package:bcrypt/bcrypt.dart';

/// Hashes and checks passwords. Services depend on this interface, so unit
/// tests can use a fast fake instead of real bcrypt.
abstract interface class PasswordHasher {
  String hash(String password);

  /// `false` for a wrong password *or* a malformed hash (never throws).
  bool verify(String password, String hash);
}

/// bcrypt with a configurable work factor ([cost], 4–31).
///
/// bcrypt only uses the first 72 bytes of a password; the request schemas
/// cap passwords at 72 characters so nothing is silently ignored.
class BcryptPasswordHasher implements PasswordHasher {
  const BcryptPasswordHasher({this.cost = 10});

  final int cost;

  @override
  String hash(String password) =>
      BCrypt.hashpw(password, BCrypt.gensalt(logRounds: cost));

  @override
  bool verify(String password, String hash) {
    try {
      return BCrypt.checkpw(password, hash);
    } catch (_) {
      return false; // e.g. the '!' placeholder from migration v002
    }
  }
}
