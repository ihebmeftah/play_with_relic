import '../core/exceptions/app_exception.dart';
import '../repositories/admin_repository.dart';
import '../repositories/user_repository.dart';

/// An email identifies one account across *both* `admins` and `users`
/// (login looks in both), so it must be free in both tables. 409 otherwise.
Future<void> ensureEmailFree(
  String email, {
  required AdminRepository admins,
  required UserRepository users,
}) async {
  if (await admins.findByEmail(email) != null ||
      await users.findByEmail(email) != null) {
    throw ConflictException('Email $email is already in use');
  }
}
