import '../core/exceptions/app_exception.dart';
import '../dtos/meeting/meeting_request_dtos.dart';
import '../dtos/meeting/meeting_schemas.dart';
import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/meeting.dart';
import '../entities/permission.dart';
import '../entities/project.dart';
import '../entities/role.dart';
import '../repositories/meeting_repository.dart';
import '../repositories/project_repository.dart';
import 'workspace.dart';

typedef AttendeeView = ({Account account, bool required});

/// A meeting with its project and people resolved, for one caller.
typedef MeetingView = ({
  Meeting meeting,
  Project? project,
  Account? organizer,
  List<AttendeeView> attendees,
  bool canEdit,
});

/// Business logic for meetings. The admin sees and edits every meeting of
/// the workspace; a user sees the ones they organise or are invited to
/// (others are 404) and, with `meetings.create`, edits their own (403 for
/// the rest). Knows nothing about HTTP.
class MeetingService {
  MeetingService(this._meetings, this._workspace, this._projects);

  final MeetingRepository _meetings;
  final Workspace _workspace;
  final ProjectRepository _projects;

  /// The caller's meetings that overlap [from]..[to] (`null` = no limit),
  /// earliest first.
  Future<List<MeetingView>> list(
    Account caller, {
    DateTime? from,
    DateTime? to,
  }) async => _views(
    caller,
    await _meetings.findAllByAdmin(
      caller.orgId,
      from: from,
      to: to,
      visibleTo: caller.role == Role.user ? caller.id : null,
    ),
  );

  Future<MeetingView> getById(Account caller, int id) async =>
      _view(caller, await _visible(caller, id));

  /// Who can be invited: the active people of the workspace.
  Future<List<Account>> people(Account caller) async => [
    for (final a in await _workspace.members(caller.orgId))
      if (isActiveAccount(a)) a,
  ];

  Future<MeetingView> create(Account caller, CreateMeetingDto dto) async {
    final (startsAt, endsAt) = (
      parseInstant(dto.startsAt)!,
      parseInstant(dto.endsAt)!,
    );
    _ensureOrder(startsAt, endsAt);
    await _ensureProject(caller, dto.projectId);
    return _view(
      caller,
      await _meetings.create(
        Meeting(
          id: 0,
          title: dto.title,
          description: _blankToNull(dto.description),
          location: _blankToNull(dto.location),
          startsAt: startsAt,
          endsAt: endsAt,
          projectId: dto.projectId,
          organizer: caller.ref,
          adminId: caller.orgId,
          attendees: await _attendees(caller, dto.attendees, caller.ref),
          createdAt: DateTime.now(),
        ),
      ),
    );
  }

  /// Partial update; `attendees` replaces the whole list.
  Future<MeetingView> update(
    Account caller,
    int id,
    UpdateMeetingDto dto,
  ) async {
    final m = await _editable(caller, id);
    final startsAt = dto.startsAt == null
        ? m.startsAt
        : parseInstant(dto.startsAt!)!;
    final endsAt = dto.endsAt == null ? m.endsAt : parseInstant(dto.endsAt!)!;
    _ensureOrder(startsAt, endsAt);
    if (dto.sent('projectId') && dto.projectId != m.projectId) {
      await _ensureProject(caller, dto.projectId);
    }
    return _view(
      caller,
      await _meetings.update(
        m.copyWith(
          title: dto.title ?? m.title,
          description: dto.sent('description')
              ? _blankToNull(dto.description)
              : m.description,
          location: dto.sent('location')
              ? _blankToNull(dto.location)
              : m.location,
          startsAt: startsAt,
          endsAt: endsAt,
          projectId: dto.sent('projectId') ? dto.projectId : m.projectId,
          attendees: dto.attendees == null
              ? m.attendees
              : await _attendees(
                  caller,
                  dto.attendees!,
                  m.organizer,
                  already: {for (final a in m.attendees) a.account},
                ),
          updatedAt: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> delete(Account caller, int id) async {
    await _editable(caller, id);
    if (!await _meetings.delete(id)) throw _notFound(id);
  }

  /// [invited] as entities. Everyone must be an active member of the
  /// workspace ([already] invited people may have been deactivated since),
  /// listed once, and not the organizer: 422 otherwise.
  Future<List<MeetingAttendee>> _attendees(
    Account caller,
    List<AttendeeDto> invited,
    AccountRef? organizer, {
    Set<AccountRef> already = const {},
  }) async {
    if (invited.isEmpty) return const [];
    final members = {
      for (final a in await _workspace.members(caller.orgId)) a.ref: a,
    };
    final seen = <AccountRef>{};
    return [
      for (final a in invited)
        MeetingAttendee(
          account: _checked(
            AccountRef(role: a.role, id: a.id),
            members,
            already,
            seen,
            organizer,
          ),
          required: a.required,
        ),
    ];
  }

  static AccountRef _checked(
    AccountRef ref,
    Map<AccountRef, Account> members,
    Set<AccountRef> already,
    Set<AccountRef> seen,
    AccountRef? organizer,
  ) {
    final account = members[ref];
    final problem = account == null
        ? '${ref.role.name} ${ref.id} not found'
        : !isActiveAccount(account) && !already.contains(ref)
        ? '${account.name} is deactivated'
        : ref == organizer
        ? '${account.name} organises the meeting and already attends'
        : !seen.add(ref)
        ? '${account.name} is listed twice'
        : null;
    if (problem != null) throw ValidationException({'attendees': problem});
    return ref;
  }

  Future<Meeting> _visible(Account caller, int id) async {
    final m = await _meetings.findById(id);
    final visible =
        m != null &&
        m.adminId == caller.orgId &&
        (caller.role == Role.admin ||
            m.organizer == caller.ref ||
            m.attendees.any((a) => a.account == caller.ref));
    if (!visible) throw _notFound(id);
    return m;
  }

  Future<Meeting> _editable(Account caller, int id) async {
    final m = await _visible(caller, id);
    if (!_canEdit(caller, m)) {
      throw const ForbiddenException(
        'Only the organizer or the admin can change this meeting',
      );
    }
    return m;
  }

  static bool _canEdit(Account caller, Meeting m) =>
      caller.role == Role.admin ||
      (m.organizer == caller.ref && caller.can(Permission.meetingsCreate));

  /// The project must be one the caller sees (422 otherwise).
  Future<void> _ensureProject(Account caller, int? id) async {
    if (id == null) return;
    final project = await _projects.findById(id);
    final visible =
        project != null &&
        project.adminId == caller.orgId &&
        (caller.can(Permission.projectsViewAll) ||
            (await _projects.idsVisibleTo(
              caller.orgId,
              caller.id,
            )).contains(id));
    if (!visible) {
      throw ValidationException({'projectId': 'Project $id not found'});
    }
  }

  static void _ensureOrder(DateTime startsAt, DateTime endsAt) {
    if (!endsAt.isAfter(startsAt)) {
      throw ValidationException({'endsAt': 'Must be after the start'});
    }
  }

  Future<MeetingView> _view(Account caller, Meeting m) async =>
      (await _views(caller, [m])).single;

  Future<List<MeetingView>> _views(Account caller, List<Meeting> list) async {
    if (list.isEmpty) return const [];
    final members = {
      for (final a in await _workspace.members(caller.orgId)) a.ref: a,
    };
    final projects = {
      for (final p in await _projects.findByIds({
        for (final m in list) ?m.projectId,
      }))
        p.id: p,
    };
    return [
      for (final m in list)
        (
          meeting: m,
          project: projects[m.projectId],
          organizer: members[m.organizer],
          attendees: [
            for (final a in m.attendees)
              if (members[a.account] case final account?)
                (account: account, required: a.required),
          ],
          canEdit: _canEdit(caller, m),
        ),
    ];
  }

  static NotFoundException _notFound(int id) =>
      NotFoundException('Meeting $id not found');

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
