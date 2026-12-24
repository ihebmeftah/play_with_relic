import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import '../../entities/role.dart';
import 'meeting_schemas.dart';

part 'meeting_request_dtos.freezed.dart';
part 'meeting_request_dtos.g.dart';

/// One invited person; `required` defaults to `true`.
@freezed
abstract class AttendeeDto with _$AttendeeDto {
  const factory AttendeeDto({
    required Role role,
    required int id,
    @Default(true) bool required,
  }) = _AttendeeDto;

  factory AttendeeDto.fromJson(Map<String, dynamic> json) =>
      _$AttendeeDtoFromJson(json);
}

/// Input DTO for `POST /api/v1/meetings`; the caller is the organizer.
/// `startsAt` / `endsAt` are validated instants ([parseInstant]).
@freezed
abstract class CreateMeetingDto with _$CreateMeetingDto {
  const factory CreateMeetingDto({
    required String title,
    String? description,
    String? location,
    required String startsAt,
    required String endsAt,
    int? projectId,
    @Default(<AttendeeDto>[]) List<AttendeeDto> attendees,
  }) = _CreateMeetingDto;

  factory CreateMeetingDto.fromJson(Map<String, dynamic> json) =>
      _$CreateMeetingDtoFromJson(json);

  /// Validates against [createMeetingSchema]; throws `ValidationException`.
  factory CreateMeetingDto.validated(Map<String, dynamic> json) =>
      validate(createMeetingSchema, json, CreateMeetingDto.fromJson);
}

/// Input DTO for `PUT/PATCH /api/v1/meetings/:id`. All fields optional.
@freezed
abstract class UpdateMeetingDto with _$UpdateMeetingDto {
  const UpdateMeetingDto._();

  const factory UpdateMeetingDto({
    String? title,
    String? description,
    String? location,
    String? startsAt,
    String? endsAt,
    int? projectId,

    /// The whole new list; absent = unchanged.
    List<AttendeeDto>? attendees,

    /// Keys present in the body: present + `null` clears a nullable field.
    // ignore: invalid_annotation_target
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(<String>{})
    Set<String> sentKeys,
  }) = _UpdateMeetingDto;

  factory UpdateMeetingDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateMeetingDtoFromJson(json);

  /// Validates against [updateMeetingSchema]; throws `ValidationException`.
  factory UpdateMeetingDto.validated(Map<String, dynamic> json) => validate(
    updateMeetingSchema,
    json,
    UpdateMeetingDto.fromJson,
  ).copyWith(sentKeys: json.keys.toSet());

  bool sent(String key) => sentKeys.contains(key);
}
