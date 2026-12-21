/// Which kind of account a token belongs to. Not stored in the database:
/// it is the table the account lives in (`admins` or `users`), carried in
/// the JWT `role` claim.
enum Role {
  /// A row in `users`: can log in and read their own profile.
  user,

  /// A row in `admins`: manages their own users.
  admin;

  /// Parses a claim value; unknown values fall back to the least privilege.
  static Role parse(String value) =>
      Role.values.firstWhere((r) => r.name == value, orElse: () => Role.user);
}
