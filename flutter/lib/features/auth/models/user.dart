import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonEnum()
enum UserRole {
  user,
  admin,
  @JsonValue('__unknown__')
  unknown;

  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.user => 'Member',
    UserRole.unknown => 'Member',
  };
}

/// The API's Account object (`GET /auth/me`, `login.user`, `register.user`):
/// an admin (`admins` table) or a member (`users` table, owned by [adminId]).
@JsonSerializable()
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.adminId,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  final int id;
  final String name;
  final String email;

  @JsonKey(unknownEnumValue: UserRole.unknown)
  final UserRole role;

  /// For members only: the admin who owns this account.
  final int? adminId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  bool get isAdmin => role == UserRole.admin;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// Up to two initials for avatars.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
