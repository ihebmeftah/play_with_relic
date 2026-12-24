import 'package:json_annotation/json_annotation.dart';

import '../../auth/models/user.dart';
import '../../inbox/models/inbox.dart' show AccountRef;
import '../../projects/models/project.dart';
import '../../tasks/models/task.dart';

part 'calendar.g.dart';

/// Someone in the workspace (meeting people, search results).
@JsonSerializable(createToJson: false)
class Person {
  const Person({
    required this.role,
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory Person.fromJson(Map<String, dynamic> json) => _$PersonFromJson(json);

  @JsonKey(unknownEnumValue: UserRole.unknown)
  final UserRole role;
  final int id;
  final String name;
  final String email;
  final String? avatarUrl;

  AccountRef get ref => AccountRef(role: role, id: id);

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();
}

/// An invited [person]; not [required] = optional.
@JsonSerializable(createToJson: false)
class Attendee {
  const Attendee({required this.person, required this.required});

  factory Attendee.fromJson(Map<String, dynamic> json) =>
      _$AttendeeFromJson(json);

  final Person person;
  final bool required;
}

/// `/api/v1/meetings`. [startsAt] / [endsAt] are local. [canEdit]: the
/// signed-in account may change or delete it.
@JsonSerializable(createToJson: false)
class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    this.description,
    this.location,
    required this.startsAt,
    required this.endsAt,
    this.project,
    this.organizer,
    this.attendees = const [],
    this.canEdit = false,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) =>
      _$MeetingFromJson(json);

  final int id;
  final String title;
  final String? description;

  /// A room or a link.
  final String? location;
  @JsonKey(fromJson: _local)
  final DateTime startsAt;
  @JsonKey(fromJson: _local)
  final DateTime endsAt;
  final TaskProject? project;

  /// `null` = their account was deleted.
  final Person? organizer;
  final List<Attendee> attendees;
  final bool canEdit;

  static DateTime _local(String value) => DateTime.parse(value).toLocal();
}

/// `{id, name, status, priority, startDate, dueDate}` of a project.
@JsonSerializable(createToJson: false)
class ProjectSummary {
  const ProjectSummary({
    required this.id,
    required this.name,
    required this.status,
    this.startDate,
    this.dueDate,
  });

  factory ProjectSummary.fromJson(Map<String, dynamic> json) =>
      _$ProjectSummaryFromJson(json);

  final int id;
  final String name;
  @JsonKey(unknownEnumValue: ProjectStatus.unknown)
  final ProjectStatus status;
  final DateTime? startDate;
  final DateTime? dueDate;
}

/// What the calendar can show or hide.
enum CalendarKind {
  meetings('Meetings'),
  tasks('Tasks'),
  projects('Projects');

  const CalendarKind(this.label);

  final String label;
}

/// One thing on one day.
sealed class CalendarEntry {
  const CalendarEntry();

  CalendarKind get kind;
  String get title;
}

final class MeetingEntry extends CalendarEntry {
  const MeetingEntry(this.meeting);

  final Meeting meeting;

  @override
  CalendarKind get kind => CalendarKind.meetings;
  @override
  String get title => meeting.title;
}

final class TaskEntry extends CalendarEntry {
  const TaskEntry(this.task);

  final Task task;

  @override
  CalendarKind get kind => CalendarKind.tasks;
  @override
  String get title => task.title;
}

/// [project] starts ([isStart]) or is due on this day.
final class ProjectEntry extends CalendarEntry {
  const ProjectEntry(this.project, {required this.isStart});

  final ProjectSummary project;
  final bool isStart;

  @override
  CalendarKind get kind => CalendarKind.projects;
  @override
  String get title => '${project.name} ${isStart ? 'starts' : 'is due'}';
}

/// `GET /api/v1/calendar`.
@JsonSerializable(createToJson: false)
class CalendarData {
  CalendarData({
    this.projects = const [],
    this.tasks = const [],
    this.meetings = const [],
  });

  factory CalendarData.fromJson(Map<String, dynamic> json) =>
      _$CalendarDataFromJson(json);

  final List<ProjectSummary> projects;
  final List<Task> tasks;
  final List<Meeting> meetings;

  /// Entries by local day: project dates, then meetings by start time, then
  /// tasks. A meeting over midnight is on each of its days.
  late final Map<DateTime, List<CalendarEntry>> _byDay = () {
    final map = <DateTime, List<CalendarEntry>>{};
    void add(DateTime? date, CalendarEntry entry) {
      if (date != null) (map[dayOf(date)] ??= []).add(entry);
    }

    for (final p in projects) {
      add(p.startDate, ProjectEntry(p, isStart: true));
      add(p.dueDate, ProjectEntry(p, isStart: false));
    }
    for (final m in [
      ...meetings,
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt))) {
      final last = dayOf(m.endsAt.subtract(const Duration(microseconds: 1)));
      // Capped, so a mistyped year can't fill the map.
      for (
        var day = dayOf(m.startsAt), n = 0;
        !day.isAfter(last) && n < 60;
        day = addDays(day, 1), n++
      ) {
        add(day, MeetingEntry(m));
      }
    }
    for (final t in tasks) {
      add(t.dueDate, TaskEntry(t));
    }
    return map;
  }();

  List<CalendarEntry> on(DateTime day) => _byDay[dayOf(day)] ?? const [];
}

/// Local midnight of [t].
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// Calendar days, not 24 h steps (clock changes).
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// The six weeks (Monday first) that show [month].
List<DateTime> monthGrid(DateTime month) {
  final first = DateTime(month.year, month.month);
  return [for (var i = 0; i < 42; i++) addDays(first, i + 1 - first.weekday)];
}
