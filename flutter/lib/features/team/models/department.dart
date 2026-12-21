import 'package:json_annotation/json_annotation.dart';

part 'department.g.dart';

/// A department of the caller (`GET /api/v1/departments`).
@JsonSerializable(createToJson: false)
class Department {
  const Department({
    required this.id,
    required this.name,
    this.description,
    required this.userCount,
    required this.createdAt,
    this.updatedAt,
  });

  factory Department.fromJson(Map<String, dynamic> json) =>
      _$DepartmentFromJson(json);

  final int id;
  final String name;
  final String? description;

  /// Members in this department.
  final int userCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
}
