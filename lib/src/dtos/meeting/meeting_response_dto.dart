import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/account.dart';
import '../../entities/role.dart';
import '../../services/meeting_service.dart';
import '../auth/avatar_url.dart';

part 'meeting_response_dto.freezed.dart';
part 'meeting_response_dto.g.dart';

/// Someone in the workspace, as people pickers and search show them.
@freezed
abstract class PersonDto with _$PersonDto {
  const factory PersonDto({
    required Role role,
    required int id,
    required String name,
    required String email,
    String? avatarUrl,
  }) = _PersonDto;

  factory PersonDto.fromJson(Map<String, dynamic> json) =>
      _$PersonDtoFromJson(json);

  factory PersonDto.fromAccount(Account a) => PersonDto(
    role: a.role,
    id: a.id,
    name: a.name,
    email: a.email,
    avatarUrl: avatarUrlOf(a.avatar),
  );
}

/// An invited person.
@freezed
abstract class MeetingAttendeeDto with _$MeetingAttendeeDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory MeetingAttendeeDto({
    required PersonDto person,
    required bool required,
  }) = _MeetingAttendeeDto;

  factory MeetingAttendeeDto.fromJson(Map<String, dynamic> json) =>
      _$MeetingAttendeeDtoFromJson(json);
}

/// `{id, name}` of the meeting's project.
@freezed
abstract class MeetingProjectDto with _$MeetingProjectDto {
  const factory MeetingProjectDto({required int id, required String name}) =
      _MeetingProjectDto;

  factory MeetingProjectDto.fromJson(Map<String, dynamic> json) =>
      _$MeetingProjectDtoFromJson(json);
}

/// Output DTO: a meeting with its people. `canEdit` = the caller may
/// change or delete it.
@freezed
abstract class MeetingResponseDto with _$MeetingResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory MeetingResponseDto({
    required int id,
    required String title,
    String? description,
    String? location,
    required DateTime startsAt,
    required DateTime endsAt,
    MeetingProjectDto? project,
    PersonDto? organizer,
    required List<MeetingAttendeeDto> attendees,
    required bool canEdit,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _MeetingResponseDto;

  factory MeetingResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MeetingResponseDtoFromJson(json);

  factory MeetingResponseDto.fromView(MeetingView v) => MeetingResponseDto(
    id: v.meeting.id,
    title: v.meeting.title,
    description: v.meeting.description,
    location: v.meeting.location,
    startsAt: v.meeting.startsAt.toUtc(),
    endsAt: v.meeting.endsAt.toUtc(),
    project: switch (v.project) {
      final p? => MeetingProjectDto(id: p.id, name: p.name),
      null => null,
    },
    organizer: switch (v.organizer) {
      final o? => PersonDto.fromAccount(o),
      null => null,
    },
    attendees: [
      for (final a in v.attendees)
        MeetingAttendeeDto(
          person: PersonDto.fromAccount(a.account),
          required: a.required,
        ),
    ],
    canEdit: v.canEdit,
    createdAt: v.meeting.createdAt.toUtc(),
    updatedAt: v.meeting.updatedAt?.toUtc(),
  );
}
