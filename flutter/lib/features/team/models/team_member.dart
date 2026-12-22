import 'package:json_annotation/json_annotation.dart';

import '../../auth/models/permission.dart';

part 'team_member.g.dart';

/// A user of the caller's team (`GET /api/v1/users`), owned by the admin.
/// Named `TeamMember` to keep it apart from the signed-in `User`.
@JsonSerializable(createToJson: false)
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.adminId,
    this.departmentId,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.lastSeenAt,
    this.online = false,
    this.avatarUrl,
    this.permissions = const [],
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) =>
      _$TeamMemberFromJson(json);

  final int id;
  final String name;
  final String email;
  final int adminId;
  final int? departmentId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// `false` = deactivated by the admin: can't sign in.
  @JsonKey(defaultValue: true)
  final bool isActive;

  /// Last time connected to the app; `null` = never.
  final DateTime? lastSeenAt;

  /// Connected right now (when the page was loaded).
  @JsonKey(defaultValue: false)
  final bool online;

  /// Profile photo path on the API (`/api/v1/avatars/...`); `null` = none.
  final String? avatarUrl;

  /// Permission keys (`projects.create`, …), as the API sends them.
  @JsonKey(defaultValue: <String>[])
  final List<String> permissions;

  /// The known [permissions].
  Set<Permission> get grants => Permission.parseAll(permissions);

  /// Up to two initials for avatars.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }
}
