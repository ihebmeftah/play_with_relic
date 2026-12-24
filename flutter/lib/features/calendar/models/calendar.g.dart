// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Person _$PersonFromJson(Map<String, dynamic> json) => Person(
  role: $enumDecode(
    _$UserRoleEnumMap,
    json['role'],
    unknownValue: UserRole.unknown,
  ),
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  avatarUrl: json['avatarUrl'] as String?,
);

const _$UserRoleEnumMap = {
  UserRole.user: 'user',
  UserRole.admin: 'admin',
  UserRole.unknown: '__unknown__',
};

Attendee _$AttendeeFromJson(Map<String, dynamic> json) => Attendee(
  person: Person.fromJson(json['person'] as Map<String, dynamic>),
  required: json['required'] as bool,
);

Meeting _$MeetingFromJson(Map<String, dynamic> json) => Meeting(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  location: json['location'] as String?,
  startsAt: Meeting._local(json['startsAt'] as String),
  endsAt: Meeting._local(json['endsAt'] as String),
  project: json['project'] == null
      ? null
      : TaskProject.fromJson(json['project'] as Map<String, dynamic>),
  organizer: json['organizer'] == null
      ? null
      : Person.fromJson(json['organizer'] as Map<String, dynamic>),
  attendees:
      (json['attendees'] as List<dynamic>?)
          ?.map((e) => Attendee.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  canEdit: json['canEdit'] as bool? ?? false,
);

ProjectSummary _$ProjectSummaryFromJson(Map<String, dynamic> json) =>
    ProjectSummary(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      status: $enumDecode(
        _$ProjectStatusEnumMap,
        json['status'],
        unknownValue: ProjectStatus.unknown,
      ),
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
    );

const _$ProjectStatusEnumMap = {
  ProjectStatus.planning: 'planning',
  ProjectStatus.active: 'active',
  ProjectStatus.onHold: 'onHold',
  ProjectStatus.completed: 'completed',
  ProjectStatus.cancelled: 'cancelled',
  ProjectStatus.unknown: 'unknown',
};

CalendarData _$CalendarDataFromJson(Map<String, dynamic> json) => CalendarData(
  projects:
      (json['projects'] as List<dynamic>?)
          ?.map((e) => ProjectSummary.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  tasks:
      (json['tasks'] as List<dynamic>?)
          ?.map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  meetings:
      (json['meetings'] as List<dynamic>?)
          ?.map((e) => Meeting.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);
