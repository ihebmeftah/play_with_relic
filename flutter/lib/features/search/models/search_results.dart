import 'package:json_annotation/json_annotation.dart';

import '../../calendar/models/calendar.dart';
import '../../tasks/models/task.dart';

part 'search_results.g.dart';

/// One thing found.
sealed class SearchHit {
  const SearchHit();
}

final class TaskHit extends SearchHit {
  const TaskHit(this.task);
  final Task task;
}

final class ProjectHit extends SearchHit {
  const ProjectHit(this.project);
  final ProjectSummary project;
}

final class MeetingHit extends SearchHit {
  const MeetingHit(this.meeting);
  final Meeting meeting;
}

/// [canMessage]: a chat with [person] can be opened.
@JsonSerializable(createToJson: false)
final class PersonHit extends SearchHit {
  const PersonHit({required this.person, required this.canMessage});

  factory PersonHit.fromJson(Map<String, dynamic> json) =>
      _$PersonHitFromJson(json);

  final Person person;
  final bool canMessage;
}

/// `GET /api/v1/search`: up to 6 of each kind.
@JsonSerializable(createToJson: false)
class SearchResults {
  const SearchResults({
    this.tasks = const [],
    this.projects = const [],
    this.people = const [],
    this.meetings = const [],
  });

  factory SearchResults.fromJson(Map<String, dynamic> json) =>
      _$SearchResultsFromJson(json);

  final List<Task> tasks;
  final List<ProjectSummary> projects;
  final List<PersonHit> people;
  final List<Meeting> meetings;

  /// The non-empty groups, in display order.
  List<(String title, List<SearchHit> hits)> get groups => [
    if (tasks.isNotEmpty) ('Tasks', [for (final t in tasks) TaskHit(t)]),
    if (projects.isNotEmpty)
      ('Projects', [for (final p in projects) ProjectHit(p)]),
    if (meetings.isNotEmpty)
      ('Meetings', [for (final m in meetings) MeetingHit(m)]),
    if (people.isNotEmpty) ('People', people),
  ];
}
