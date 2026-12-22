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
    this.avatarUrl,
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

  /// Profile photo, as a path relative to the API base URL
  /// (`/api/v1/avatars/...`); `null` = no photo (initials are shown).
  final String? avatarUrl;

  /// Absolute URL of the photo on the API at [apiBaseUrl], or `null`.
  Uri? avatarUri(String apiBaseUrl) {
    final path = avatarUrl;
    if (path == null || path.isEmpty) return null;
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    return Uri.tryParse('$base$path');
  }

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
