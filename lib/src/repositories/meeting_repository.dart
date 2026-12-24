import 'package:orm/query.dart';

import '../core/exceptions/app_exception.dart';
import '../database/connection.dart';
import '../entities/account_ref.dart';
import '../entities/meeting.dart';
import '../entities/role.dart';
import '../models/models.dart';

/// Data-access contract for meetings (with their attendees).
abstract interface class MeetingRepository {
  /// [adminId]'s meetings, earliest first; only those that overlap
  /// [from]..[to] when given, and, with [visibleTo], that user [visibleTo]
  /// organises or is invited to.
  Future<List<Meeting>> findAllByAdmin(
    int adminId, {
    DateTime? from,
    DateTime? to,
    int? visibleTo,
  });
  Future<Meeting?> findById(int id);

  /// Inserts [meeting] and its attendees (`id`/`createdAt` are ignored).
  Future<Meeting> create(Meeting meeting);

  /// Saves every field but `id`, `organizer`, `adminId`, `createdAt`, and
  /// replaces the attendees.
  Future<Meeting> update(Meeting meeting);
  Future<bool> delete(int id);
}

/// PostgreSQL implementation using `package:orm`.
class OrmMeetingRepository implements MeetingRepository {
  OrmMeetingRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Meeting>> findAllByAdmin(
    int adminId, {
    DateTime? from,
    DateTime? to,
    int? visibleTo,
  }) async {
    final List<int>? ids = visibleTo == null
        ? null
        : await _idsVisibleTo(adminId, visibleTo);
    if (ids != null && ids.isEmpty) return const [];
    final rows = await _db.meetings
        .where(
          adminId: eq(adminId),
          startsAt: to == null ? null : lt(to),
          endsAt: from == null ? null : gt(from),
          id: ids == null ? null : oneOf(ids),
        )
        .orderBy(startsAt: asc)
        .all();
    if (rows.isEmpty) return const [];
    final attendees = await _db.meetingAttendees
        .where(meetingId: oneOf([for (final r in rows) r.id]))
        .orderBy(id: asc)
        .all();
    final byMeeting = <int, List<MeetingAttendeeRow>>{};
    for (final a in attendees) {
      (byMeeting[a.meetingId] ??= []).add(a);
    }
    return [for (final r in rows) r.toEntity(byMeeting[r.id] ?? const [])];
  }

  Future<List<int>> _idsVisibleTo(int adminId, int userId) async {
    final result = await _db.session.run(
      'SELECT "m"."id" FROM "meetings" "m" WHERE "m"."admin_id" = \$1 '
      'AND ("m"."organizer_user_id" = \$2 OR EXISTS (SELECT 1 FROM '
      '"meeting_attendees" "a" WHERE "a"."meeting_id" = "m"."id" '
      'AND "a"."attendee_user_id" = \$2))',
      parameters: [adminId, userId],
    );
    return [for (final row in result.rows) (row[0] as num).toInt()];
  }

  @override
  Future<Meeting?> findById(int id) async {
    final row = await _db.meetings.get(id);
    if (row == null) return null;
    final attendees = await _db.meetingAttendees
        .where(meetingId: eq(id))
        .orderBy(id: asc)
        .all();
    return row.toEntity(attendees);
  }

  @override
  Future<Meeting> create(Meeting m) => _db.transaction((tx) async {
    final row = await tx.meetings.create(
      title: m.title,
      description: m.description,
      location: m.location,
      startsAt: m.startsAt,
      endsAt: m.endsAt,
      projectId: m.projectId,
      organizerAdminId: m.organizer.idAs(Role.admin),
      organizerUserId: m.organizer.idAs(Role.user),
      adminId: m.adminId,
      createdAt: DateTime.now(),
    );
    return row.toEntity(await _addAttendees(tx, row.id, m.attendees));
  });

  @override
  Future<Meeting> update(Meeting m) => _db.transaction((tx) async {
    final row = await tx.meetings.update(
      m.id,
      title: m.title,
      description: m.description,
      location: m.location,
      startsAt: m.startsAt,
      endsAt: m.endsAt,
      projectId: m.projectId,
      updatedAt: m.updatedAt ?? DateTime.now(),
    );
    if (row == null) throw NotFoundException('Meeting ${m.id} not found');
    final old = await tx.meetingAttendees.where(meetingId: eq(m.id)).all();
    for (final a in old) {
      await tx.meetingAttendees.delete(a.id);
    }
    return row.toEntity(await _addAttendees(tx, m.id, m.attendees));
  });

  static Future<List<MeetingAttendeeRow>> _addAttendees(
    AppSession tx,
    int meetingId,
    List<MeetingAttendee> attendees,
  ) async => [
    for (final a in attendees)
      await tx.meetingAttendees.create(
        meetingId: meetingId,
        attendeeAdminId: a.account.idAs(Role.admin),
        attendeeUserId: a.account.idAs(Role.user),
        isRequired: a.required,
      ),
  ];

  @override
  Future<bool> delete(int id) async => await _db.meetings.delete(id) > 0;
}

extension on AccountRef? {
  /// The id if this account has [role], else `null` (the other FK is set).
  int? idAs(Role role) => this?.role == role ? this!.id : null;
}

AccountRef? _ref(int? adminId, int? userId) => switch ((adminId, userId)) {
  (final id?, _) => AccountRef(role: Role.admin, id: id),
  (_, final id?) => AccountRef(role: Role.user, id: id),
  _ => null,
};

extension on MeetingRow {
  Meeting toEntity(List<MeetingAttendeeRow> attendees) => Meeting(
    id: id,
    title: title,
    description: description,
    location: location,
    startsAt: startsAt.toUtc(),
    endsAt: endsAt.toUtc(),
    projectId: projectId,
    organizer: _ref(organizerAdminId, organizerUserId),
    adminId: adminId,
    attendees: [
      for (final a in attendees)
        MeetingAttendee(
          account: _ref(a.attendeeAdminId, a.attendeeUserId)!,
          required: a.isRequired,
        ),
    ],
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
