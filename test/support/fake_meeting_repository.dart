import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/meeting.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/repositories/meeting_repository.dart';

/// In-memory [MeetingRepository] for unit tests (no DB, no cascades).
class FakeMeetingRepository implements MeetingRepository {
  final rows = <int, Meeting>{};
  var _nextId = 1;

  @override
  Future<List<Meeting>> findAllByAdmin(
    int adminId, {
    DateTime? from,
    DateTime? to,
    int? visibleTo,
  }) async {
    final me = visibleTo == null
        ? null
        : AccountRef(role: Role.user, id: visibleTo);
    return rows.values
        .where(
          (m) =>
              m.adminId == adminId &&
              (to == null || m.startsAt.isBefore(to)) &&
              (from == null || m.endsAt.isAfter(from)) &&
              (me == null ||
                  m.organizer == me ||
                  m.attendees.any((a) => a.account == me)),
        )
        .toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<Meeting?> findById(int id) async => rows[id];

  @override
  Future<Meeting> create(Meeting m) async {
    final row = m.copyWith(id: _nextId++);
    return rows[row.id] = row;
  }

  @override
  Future<Meeting> update(Meeting m) async => rows[m.id] = m;

  @override
  Future<bool> delete(int id) async => rows.remove(id) != null;
}
