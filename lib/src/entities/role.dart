/// What a user is allowed to do.
///
/// Stored as its [name] (`user` / `admin`) in the `users.role` column.
enum Role {
  /// Can log in and read.
  user,

  /// Can also create, update and delete users.
  admin;

  /// Parses a stored value; unknown values fall back to the least privilege.
  static Role parse(String value) =>
      Role.values.firstWhere((r) => r.name == value, orElse: () => Role.user);
}
