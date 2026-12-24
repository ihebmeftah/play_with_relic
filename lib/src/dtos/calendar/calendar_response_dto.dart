import 'package:freezed_annotation/freezed_annotation.dart';

import '../../services/calendar_service.dart';
import '../meeting/meeting_response_dto.dart';
import '../project/project_summary_dto.dart';
import '../task/task_response_dto.dart';

part 'calendar_response_dto.freezed.dart';
part 'calendar_response_dto.g.dart';

/// Output DTO of `GET /api/v1/calendar`.
@freezed
abstract class CalendarResponseDto with _$CalendarResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory CalendarResponseDto({
    required List<ProjectSummaryDto> projects,
    required List<TaskResponseDto> tasks,
    required List<MeetingResponseDto> meetings,
  }) = _CalendarResponseDto;

  factory CalendarResponseDto.fromJson(Map<String, dynamic> json) =>
      _$CalendarResponseDtoFromJson(json);

  factory CalendarResponseDto.fromView(CalendarView v) => CalendarResponseDto(
    projects: [for (final p in v.projects) ProjectSummaryDto.fromEntity(p)],
    tasks: [for (final t in v.tasks) TaskResponseDto.fromView(t)],
    meetings: [for (final m in v.meetings) MeetingResponseDto.fromView(m)],
  );
}
