import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/department.dart';

part 'department_response_dto.freezed.dart';
part 'department_response_dto.g.dart';

/// Output DTO: the public JSON shape of a [Department].
@freezed
abstract class DepartmentResponseDto with _$DepartmentResponseDto {
  const factory DepartmentResponseDto({
    required int id,
    required String name,
    String? description,

    /// How many of the admin's users are in this department.
    required int userCount,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _DepartmentResponseDto;

  factory DepartmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DepartmentResponseDtoFromJson(json);

  factory DepartmentResponseDto.fromEntity(
    Department department, {
    required int userCount,
  }) => DepartmentResponseDto(
    id: department.id,
    name: department.name,
    description: department.description,
    userCount: userCount,
    createdAt: department.createdAt.toUtc(),
    updatedAt: department.updatedAt?.toUtc(),
  );
}
