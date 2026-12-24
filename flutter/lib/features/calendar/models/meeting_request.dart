import '../../inbox/models/inbox.dart' show AccountRef;

/// Body of `POST /api/v1/meetings` and `PATCH /api/v1/meetings/:id`. All
/// fields are always sent, so on edit a cleared field becomes `null` and
/// [attendees] (account → required?) replaces the list.
class MeetingRequest {
  const MeetingRequest({
    required this.title,
    this.description,
    this.location,
    required this.startsAt,
    required this.endsAt,
    this.projectId,
    this.attendees = const {},
  });

  final String title;
  final String? description;
  final String? location;
  final DateTime startsAt;
  final DateTime endsAt;
  final int? projectId;
  final Map<AccountRef, bool> attendees;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'location': location,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'endsAt': endsAt.toUtc().toIso8601String(),
    'projectId': projectId,
    'attendees': [
      for (final MapEntry(key: ref, value: required) in attendees.entries)
        {'role': ref.role.name, 'id': ref.id, 'required': required},
    ],
  };
}
