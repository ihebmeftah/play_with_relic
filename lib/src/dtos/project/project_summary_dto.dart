import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/project.dart';
import '../../entities/project_enums.dart';
import 'project_schemas.dart';

part 'project_summary_dto.freezed.dart';
part 'project_summary_dto.g.dart';

/// Output DTO: a project as the calendar and search show it.
@freezed
abstract class ProjectSummaryDto with _$ProjectSummaryDto {
  const factory ProjectSummaryDto({
    required int id,
    required String name,
    required ProjectStatus status,
    required ProjectPriority priority,
    String? startDate,
    String? dueDate,
  }) = _ProjectSummaryDto;

  factory ProjectSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ProjectSummaryDtoFromJson(json);

  factory ProjectSummaryDto.fromEntity(Project p) => ProjectSummaryDto(
    id: p.id,
    name: p.name,
    status: p.status,
    priority: p.priority,
    startDate: p.startDate == null ? null : formatDay(p.startDate!),
    dueDate: p.dueDate == null ? null : formatDay(p.dueDate!),
  );
}
