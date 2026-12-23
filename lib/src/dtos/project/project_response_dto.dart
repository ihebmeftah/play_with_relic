import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/attachment.dart';
import '../../entities/department.dart';
import '../../entities/project.dart';
import '../../entities/project_enums.dart';
import '../../entities/user.dart';
import 'project_schemas.dart';

import '../attachment/attachment_response_dto.dart';

part 'project_response_dto.freezed.dart';
part 'project_response_dto.g.dart';

/// `{id, name}` of a related department.
@freezed
abstract class ProjectDepartmentDto with _$ProjectDepartmentDto {
  const factory ProjectDepartmentDto({required int id, required String name}) =
      _ProjectDepartmentDto;

  factory ProjectDepartmentDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectDepartmentDtoFromJson(json);
}

/// `{id, name, email}` of the project lead.
@freezed
abstract class ProjectLeadDto with _$ProjectLeadDto {
  const factory ProjectLeadDto({
    required int id,
    required String name,
    required String email,
  }) = _ProjectLeadDto;

  factory ProjectLeadDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectLeadDtoFromJson(json);
}

/// Output DTO: a project with its department and lead embedded, so lists
/// render without extra calls. Dates are `YYYY-MM-DD`.
@freezed
abstract class ProjectResponseDto with _$ProjectResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory ProjectResponseDto({
    required int id,
    required String name,
    String? description,
    required ProjectStatus status,
    required ProjectPriority priority,
    String? startDate,
    String? dueDate,
    ProjectDepartmentDto? department,
    ProjectLeadDto? lead,
    required DateTime createdAt,
    DateTime? updatedAt,
    @Default(<AttachmentResponseDto>[]) List<AttachmentResponseDto> attachments,
  }) = _ProjectResponseDto;

  factory ProjectResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectResponseDtoFromJson(json);

  factory ProjectResponseDto.fromEntity(
    Project p, {
    Department? department,
    User? lead,
    List<Attachment> attachments = const [],
  }) => ProjectResponseDto(
    id: p.id,
    name: p.name,
    description: p.description,
    status: p.status,
    priority: p.priority,
    startDate: p.startDate == null ? null : formatDay(p.startDate!),
    dueDate: p.dueDate == null ? null : formatDay(p.dueDate!),
    department: department == null
        ? null
        : ProjectDepartmentDto(id: department.id, name: department.name),
    lead: lead == null
        ? null
        : ProjectLeadDto(id: lead.id, name: lead.name, email: lead.email),
    createdAt: p.createdAt.toUtc(),
    updatedAt: p.updatedAt?.toUtc(),
    attachments: [
      for (final a in attachments) AttachmentResponseDto.fromEntity(a),
    ],
  );
}
