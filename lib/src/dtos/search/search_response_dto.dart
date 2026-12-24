import 'package:freezed_annotation/freezed_annotation.dart';

import '../../services/search_service.dart';
import '../meeting/meeting_response_dto.dart';
import '../project/project_summary_dto.dart';
import '../task/task_response_dto.dart';

part 'search_response_dto.freezed.dart';
part 'search_response_dto.g.dart';

/// A found person. `canMessage` = the caller can open a chat with them.
@freezed
abstract class PersonHitDto with _$PersonHitDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory PersonHitDto({
    required PersonDto person,
    required bool canMessage,
  }) = _PersonHitDto;

  factory PersonHitDto.fromJson(Map<String, dynamic> json) =>
      _$PersonHitDtoFromJson(json);
}

/// Output DTO of `GET /api/v1/search`.
@freezed
abstract class SearchResponseDto with _$SearchResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory SearchResponseDto({
    required List<TaskResponseDto> tasks,
    required List<ProjectSummaryDto> projects,
    required List<PersonHitDto> people,
    required List<MeetingResponseDto> meetings,
  }) = _SearchResponseDto;

  factory SearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SearchResponseDtoFromJson(json);

  factory SearchResponseDto.fromResults(SearchResults r) => SearchResponseDto(
    tasks: [for (final t in r.tasks) TaskResponseDto.fromView(t)],
    projects: [for (final p in r.projects) ProjectSummaryDto.fromEntity(p)],
    people: [
      for (final p in r.people)
        PersonHitDto(
          person: PersonDto.fromAccount(p.account),
          canMessage: p.canMessage,
        ),
    ],
    meetings: [for (final m in r.meetings) MeetingResponseDto.fromView(m)],
  );
}
