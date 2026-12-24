import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';

part 'meeting.freezed.dart';

/// Someone invited to a meeting; not [required] = optional.
@freezed
abstract class MeetingAttendee with _$MeetingAttendee {
  const factory MeetingAttendee({
    required AccountRef account,
    @Default(true) bool required,
  }) = _MeetingAttendee;
}

/// Domain entity: a meeting (`meetings` + `meeting_attendees` tables) of
/// workspace [adminId]. [organizer] attends without being listed in
/// [attendees]; `null` = that user was deleted.
@freezed
abstract class Meeting with _$Meeting {
  const factory Meeting({
    required int id,
    required String title,
    String? description,

    /// A room or a link.
    String? location,
    required DateTime startsAt,
    required DateTime endsAt,
    int? projectId,
    AccountRef? organizer,
    required int adminId,
    @Default(<MeetingAttendee>[]) List<MeetingAttendee> attendees,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Meeting;
}
