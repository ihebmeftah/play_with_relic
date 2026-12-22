import 'package:json_annotation/json_annotation.dart';

import '../../../core/utils/api_url.dart';
import 'permission.dart';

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
    this.permissions = const [],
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

  /// Permission keys (`projects.create`, …). An admin gets them all.
  @JsonKey(defaultValue: <String>[])
  final List<String> permissions;

  /// Absolute URL of the photo on the API at [apiBaseUrl], or `null`.
  Uri? avatarUri(String apiBaseUrl) => apiUrl(apiBaseUrl, avatarUrl);

  /// Whether this account may [permission] (admins may do everything).
  bool can(Permission permission) =>
      isAdmin || permissions.contains(permission.key);

  bool canAny(Iterable<Permission> any) => any.any(can);

  /// The Team page (members list).
  bool get canSeeTeam => canAny(teamPermissions);

  /// Reading members and departments (people pickers, Team page).
  bool get canPickPeople => canAny(peoplePickerPermissions);

  /// Whether the app page at [path] is open to this account.
  bool canOpen(String path) {
    bool under(String root) => path == root || path.startsWith('$root/');
    if (under('/team')) return canSeeTeam;
    if (under('/inbox')) return can(Permission.inbox);
    return true;
  }

  /// Value-equal fingerprint of what this account may do: providers that
  /// load permission-filtered data watch it to refetch when it changes.
  String get accessKey =>
      isAdmin ? 'admin' : ([...permissions]..sort()).join(',');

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
