import 'package:acanthis/acanthis.dart';

import '../../entities/role.dart';

/// Most people one meeting may invite.
const maxAttendees = 100;

final _instant = RegExp(
  r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d{1,6})?)?(Z|[+-]\d{2}:\d{2})$',
);

/// Parses an ISO 8601 date-time **with** its offset (`Z` or `+01:00`) to
/// UTC; `null` if invalid.
DateTime? parseInstant(String value) =>
    _instant.hasMatch(value) ? DateTime.tryParse(value)?.toUtc() : null;

final _title = string()
    .max(200)
    .refine(
      onCheck: (v) => v.trim().isNotEmpty,
      error: 'Title must not be blank',
      name: 'notBlank',
    )
    .transform((v) => v.trim());

final _dateTime = string().refine(
  onCheck: (v) => parseInstant(v) != null,
  error: 'Must be a date-time with an offset (2026-12-24T09:00:00Z)',
  name: 'dateTime',
);

final _attendee = object({
  'role': string().enumerated(
    Role.values,
    message: 'Role must be admin or user',
  ),
  'id': number().integer().positive(),
  'required': boolean(),
}).optionals(['required']);

final _fields = <String, AcanthisType<dynamic>>{
  'title': _title,
  'description': string().max(2000).nullable(),
  'location': string().max(300).nullable(),
  'startsAt': _dateTime,
  'endsAt': _dateTime,
  'projectId': number().integer().positive().nullable(),
  'attendees': _attendee.list().max(
    maxAttendees,
    message: 'At most $maxAttendees people',
  ),
};

/// `title`, `startsAt` and `endsAt` are required.
final createMeetingSchema = object(_fields)
    .optionals(['description', 'location', 'projectId', 'attendees']);

/// PATCH semantics, like the other resources. `attendees` replaces the
/// whole list.
final updateMeetingSchema = object(_fields).partial().refine(
  onCheck: (m) => m.isNotEmpty,
  error: 'Provide at least one of: ${_fields.keys.join(', ')}',
  name: 'notEmpty',
);
