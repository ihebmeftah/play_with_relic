// Request bodies for the team endpoints. Hand-written `toJson` because
// `departmentId`/`description` must be sent as `null` to clear them,
// while an empty password on edit must be left out.

import '../../auth/models/permission.dart';

/// `departmentId` value used by the select for "No department".
const noDepartment = 0;

int? _departmentFrom(Object? value) =>
    (value is int && value != noDepartment) ? value : null;

String? _blankToNull(Object? value) {
  final s = (value as String? ?? '').trim();
  return s.isEmpty ? null : s;
}

/// Body of `POST /api/v1/users`.
class CreateMemberRequest {
  const CreateMemberRequest({
    required this.name,
    required this.email,
    required this.password,
    this.departmentId,
    this.permissions,
  });

  /// From `ShadFormState.value` (ids: name, email, password, departmentId).
  /// [permissions]: only when the caller is the admin (`null` = not sent,
  /// the API then gives the defaults).
  factory CreateMemberRequest.fromForm(
    Map<String, dynamic> form, {
    Set<Permission>? permissions,
  }) => CreateMemberRequest(
    name: (form['name'] as String? ?? '').trim(),
    email: (form['email'] as String? ?? '').trim(),
    password: form['password'] as String? ?? '',
    departmentId: _departmentFrom(form['departmentId']),
    permissions: permissions == null ? null : Permission.keysOf(permissions),
  );

  final String name;
  final String email;
  final String password;
  final int? departmentId;

  /// Permission keys; only the admin may send them (else 403).
  final List<String>? permissions;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    'departmentId': departmentId,
    'permissions': ?permissions,
  };
}

/// Body of `PATCH /api/v1/users/:id`. A blank [password] keeps the old one;
/// `departmentId: null` removes the member from their department.
class UpdateMemberRequest {
  const UpdateMemberRequest({
    required this.name,
    required this.email,
    this.password,
    this.departmentId,
    this.permissions,
  });

  /// [permissions] replace the member's set; `null` = left unchanged (and
  /// not sent: only the admin may send them).
  factory UpdateMemberRequest.fromForm(
    Map<String, dynamic> form, {
    Set<Permission>? permissions,
  }) => UpdateMemberRequest(
    name: (form['name'] as String? ?? '').trim(),
    email: (form['email'] as String? ?? '').trim(),
    password: _blankToNull(form['password']),
    departmentId: _departmentFrom(form['departmentId']),
    permissions: permissions == null ? null : Permission.keysOf(permissions),
  );

  final String name;
  final String email;
  final String? password;
  final int? departmentId;
  final List<String>? permissions;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': ?password,
    'departmentId': departmentId,
    'permissions': ?permissions,
  };
}

/// Body of `PATCH /api/v1/users/:id` that only (de)activates the user.
/// Deactivating ends all their sessions and logs out their open apps.
class MemberStatusRequest {
  const MemberStatusRequest({required this.isActive});

  final bool isActive;

  Map<String, dynamic> toJson() => {'isActive': isActive};
}

/// Body of `POST` and `PATCH /api/v1/departments[/:id]`. A blank
/// description is sent as `null` (clears it).
class DepartmentRequest {
  const DepartmentRequest({required this.name, this.description});

  factory DepartmentRequest.fromForm(Map<String, dynamic> form) =>
      DepartmentRequest(
        name: (form['name'] as String? ?? '').trim(),
        description: _blankToNull(form['description']),
      );

  final String name;
  final String? description;

  Map<String, dynamic> toJson() => {'name': name, 'description': description};
}
