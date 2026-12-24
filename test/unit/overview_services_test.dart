import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/reports/report_renderer.dart';
import 'package:play_with_relic/src/dtos/meeting/meeting_request_dtos.dart';
import 'package:play_with_relic/src/entities/account.dart';
import 'package:play_with_relic/src/entities/permission.dart';
import 'package:play_with_relic/src/entities/project.dart';
import 'package:play_with_relic/src/entities/project_enums.dart';
import 'package:play_with_relic/src/entities/report.dart';
import 'package:play_with_relic/src/entities/task.dart';
import 'package:play_with_relic/src/entities/task_enums.dart';
import 'package:play_with_relic/src/services/calendar_service.dart';
import 'package:play_with_relic/src/services/meeting_service.dart';
import 'package:play_with_relic/src/services/report_service.dart';
import 'package:play_with_relic/src/services/search_service.dart';
import 'package:play_with_relic/src/services/task_service.dart';
import 'package:play_with_relic/src/services/workspace.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_attachments.dart';
import '../support/fake_department_repository.dart';
import '../support/fake_meeting_repository.dart';
import '../support/fake_project_repository.dart';
import '../support/fake_task_repository.dart';
import '../support/fake_user_repository.dart';

/// Meetings, calendar, search and reports, with in-memory repositories.
void main() {
  late FakeUserRepository users;
  late FakeProjectRepository projects;
  late FakeTaskRepository tasks;
  late MeetingService meetings;
  late CalendarService calendar;
  late SearchService search;
  late ReportService reports;
  late Account admin, ada, bob;
  final now = DateTime.utc(2026, 12, 23, 23, 30);

  Future<Account> user(String name, Set<Permission> permissions) async =>
      UserAccount(
        await users.create(
          name: name,
          email: '${name.toLowerCase()}@x.io',
          passwordHash: 'h',
          adminId: admin.id,
          permissions: permissions,
        ),
      );

  Future<Task> task(
    String title, {
    int? projectId,
    int? assigneeId,
    DateTime? due,
    TaskStatus status = TaskStatus.todo,
  }) => tasks.create(
    Task(
      id: 0,
      title: title,
      status: status,
      priority: TaskPriority.medium,
      projectId: projectId,
      assigneeId: assigneeId,
      dueDate: due,
      adminId: admin.id,
      createdAt: now,
    ),
  );

  Future<Project> project(String name, {DateTime? start, DateTime? due}) =>
      projects.create(
        Project(
          id: 0,
          name: name,
          status: ProjectStatus.active,
          priority: ProjectPriority.high,
          startDate: start,
          dueDate: due,
          adminId: admin.id,
          createdAt: now,
        ),
      );

  CreateMeetingDto dto(
    String title, {
    String start = '2026-12-24T09:00:00Z',
    String end = '2026-12-24T10:00:00Z',
    int? projectId,
    List<(Account, bool)> invite = const [],
  }) => CreateMeetingDto.validated({
    'title': title,
    'startsAt': start,
    'endsAt': end,
    'projectId': projectId,
    'attendees': [
      for (final (a, required) in invite)
        {'role': a.role.name, 'id': a.id, 'required': required},
    ],
  });

  Matcher invalid(String field) => throwsA(
    isA<ValidationException>().having(
      (e) => e.details,
      'details',
      contains(field),
    ),
  );

  setUp(() async {
    users = FakeUserRepository();
    final admins = FakeAdminRepository();
    admin = AdminAccount(
      await admins.create(name: 'Boss', email: 'b@x.io', passwordHash: 'h'),
    );
    ada = await user('Ada', {Permission.meetingsCreate, Permission.inbox});
    bob = await user('Bob', {});
    projects = FakeProjectRepository();
    tasks = FakeTaskRepository();
    final workspace = Workspace(admins, users);
    final taskService = TaskService(tasks, projects, users, fakeAttachments());
    meetings = MeetingService(FakeMeetingRepository(), workspace, projects);
    calendar = CalendarService(projects, tasks, taskService, meetings);
    search = SearchService(
      projects,
      tasks,
      taskService,
      meetings,
      workspace,
      clock: () => now,
    );
    reports = ReportService(
      tasks,
      projects,
      users,
      FakeDepartmentRepository(users),
      meetings,
      clock: () => now,
    );
  });

  group('meetings', () {
    test('required and optional people; who sees and edits', () async {
      final m = await meetings.create(
        ada,
        dto('Review', invite: [(admin, true), (bob, false)]),
      );
      expect(m.organizer?.name, 'Ada');
      expect(m.canEdit, isTrue);
      expect(
        [for (final a in m.attendees) (a.account.name, a.required)],
        [('Boss', true), ('Bob', false)],
      );

      final id = m.meeting.id;
      expect((await meetings.getById(bob, id)).canEdit, isFalse);
      expect((await meetings.getById(admin, id)).canEdit, isTrue);
      expect(
        () => meetings.delete(bob, id),
        throwsA(isA<ForbiddenException>()),
      );
      final eve = await user('Eve', {Permission.meetingsCreate});
      expect(
        () => meetings.getById(eve, id),
        throwsA(isA<NotFoundException>()),
      );
      expect(await meetings.list(eve), isEmpty);
    });

    test('update replaces people, keeps what is absent', () async {
      final id = (await meetings.create(
        ada,
        dto('Review', invite: [(bob, true)]),
      )).meeting.id;
      var m = await meetings.update(
        ada,
        id,
        UpdateMeetingDto.validated({'title': 'Demo'}),
      );
      expect(m.meeting.title, 'Demo');
      expect(m.attendees, hasLength(1));
      // Someone deactivated since may stay invited.
      final row = (bob as UserAccount).user;
      await users.update(row.copyWith(isActive: false));
      m = await meetings.update(
        ada,
        id,
        UpdateMeetingDto.validated({
          'attendees': [
            {'role': 'user', 'id': bob.id, 'required': false},
          ],
        }),
      );
      expect(m.attendees.single.required, isFalse);
      expect(
        () => meetings.create(ada, dto('New', invite: [(bob, true)])),
        invalid('attendees'),
      );
      expect(
        () => meetings.update(
          ada,
          id,
          UpdateMeetingDto.validated({'endsAt': '2026-12-24T09:00:00Z'}),
        ),
        invalid('endsAt'),
      );
    });

    test('refuses bad people, dates and projects', () async {
      expect(
        () => meetings.create(ada, dto('x', invite: [(ada, true)])),
        invalid('attendees'),
      );
      expect(
        () =>
            meetings.create(ada, dto('x', invite: [(bob, true), (bob, false)])),
        invalid('attendees'),
      );
      expect(() => dto('x', start: '2026-12-24T09:00:00'), invalid('startsAt'));
      // A project Ada doesn't see.
      final p = await project('Secret');
      expect(
        () => meetings.create(ada, dto('x', projectId: p.id)),
        invalid('projectId'),
      );
      expect(
        (await meetings.create(admin, dto('x', projectId: p.id))).project?.id,
        p.id,
      );
    });
  });

  test('calendar: dated work in range, scoped', () async {
    final day = DateTime.utc(2026, 12, 24);
    final web = await project('Web', start: DateTime.utc(2026, 1, 1), due: day);
    await project('Undated');
    await task('Mine', assigneeId: ada.id, due: day, projectId: web.id);
    await task('Other', due: day);
    await task('Later', due: DateTime.utc(2027, 2, 1));
    await meetings.create(admin, dto('Private'));
    await meetings.create(admin, dto('With Ada', invite: [(ada, true)]));

    var v = await calendar.between(admin, day, day);
    expect(v.projects.map((p) => p.name), ['Web']);
    expect(
      v.tasks.map((t) => t.task.title),
      unorderedEquals(['Mine', 'Other']),
    );
    expect(v.meetings, hasLength(2));

    v = await calendar.between(ada, day, day);
    expect(v.tasks.single.project?.name, 'Web');
    expect(v.meetings.single.meeting.title, 'With Ada');

    expect(
      () => calendar.between(admin, day, DateTime.utc(2027, 12, 1)),
      invalid('to'),
    );
  });

  test('search: every kind, only what the caller sees', () async {
    await task('Ship alpha', assigneeId: bob.id, status: TaskStatus.done);
    await task('Alpha plan');
    await project('Alpha');
    await meetings.create(admin, dto('ALPHA sync', invite: [(ada, true)]));

    var r = await search.search(admin, ' alpha ');
    expect(r.tasks.map((t) => t.task.title), ['Alpha plan', 'Ship alpha']);
    expect(r.projects.single.name, 'Alpha');
    expect(r.meetings, hasLength(1));

    r = await search.search(bob, 'alpha');
    expect(r.tasks.single.task.title, 'Ship alpha');
    expect(r.projects, isEmpty);
    expect(r.meetings, isEmpty);

    // Ada has the inbox: finds people, can write to Boss but not to Bob.
    r = await search.search(ada, 'x.io');
    expect(
      {for (final p in r.people) p.account.name: p.canMessage},
      {'Boss': true, 'Bob': false},
    );
    expect((await search.search(bob, 'x.io')).people, isEmpty);
    expect((await search.search(admin, '  ')).tasks, isEmpty);
  });

  group('reports', () {
    const all = (
      from: null,
      to: null,
      projectId: null,
      utcOffset: Duration.zero,
    );

    test('tasks: period, overdue in the caller\'s day, scope', () async {
      await task('Due 23rd', due: DateTime.utc(2026, 12, 23));
      await task('No date', assigneeId: ada.id);
      var r = await reports.build(admin, ReportType.tasks, all);
      expect(r.rows.map((row) => row.first), ['Due 23rd', 'No date']);
      expect(r.rows.first.last, ''); // still the 23rd in UTC
      expect(r.generatedAt, '2026-12-23 23:30 UTC');

      r = await reports.build(admin, ReportType.tasks, (
        from: DateTime.utc(2026, 12, 1),
        to: DateTime.utc(2026, 12, 31),
        projectId: null,
        utcOffset: const Duration(hours: 1),
      ));
      expect(r.rows.single.last, 'Yes'); // already the 24th at UTC+1
      expect(r.subtitle, '2026-12-01 to 2026-12-31');

      r = await reports.build(ada, ReportType.tasks, all);
      expect(r.rows.single.first, 'No date');
      expect(r.subtitle, contains('Only what Ada can see'));
    });

    test('projects, team and meetings', () async {
      final web = await project('Web');
      await task(
        'a',
        projectId: web.id,
        assigneeId: ada.id,
        status: TaskStatus.done,
      );
      await task('b', projectId: web.id, assigneeId: ada.id);
      await meetings.create(
        ada,
        dto(
          'Sync',
          end: '2026-12-24T10:30:00Z',
          invite: [(admin, true), (bob, false)],
        ),
      );

      final p = await reports.build(admin, ReportType.projects, all);
      expect(p.rows.single.sublist(7), ['2', '1', '50%']);

      final t = await reports.build(admin, ReportType.team, all);
      expect(t.rows.first.sublist(4), ['2', '1', '0', '1', '50%']);
      expect(
        () => reports.build(ada, ReportType.team, all),
        throwsA(isA<ForbiddenException>()),
      );

      final m = await reports.build(admin, ReportType.meetings, (
        from: null,
        to: null,
        projectId: null,
        utcOffset: const Duration(hours: -5, minutes: -30),
      ));
      expect(m.columns[1].label, 'Starts (UTC-05:30)');
      expect(m.rows.single.sublist(0, 6), [
        'Sync',
        '2026-12-24 03:30',
        '1 h 30 min',
        'Ada',
        'Boss',
        'Bob',
      ]);

      expect(
        () => reports.build(bob, ReportType.tasks, (
          from: null,
          to: null,
          projectId: web.id,
          utcOffset: Duration.zero,
        )),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('files: safe CSV, valid Word XML, PDF of many rows', () async {
      final report = Report(
        type: ReportType.tasks,
        generatedAt: 'now',
        subtitle: 'Équipe & <b>',
        summary: const [(label: 'Tasks', value: '2')],
        columns: const [
          ReportColumn('Title'),
          ReportColumn('N', numeric: true),
        ],
        rows: [
          ['=HYPERLINK("http://evil")', '1'],
          ['Été, "quoted"\nمرحبا بالعالم 🎉 \u0001', '2'],
          for (var i = 0; i < 300; i++) ['Row $i ${'long ' * 200}', '$i'],
        ],
      );
      final renderer = ReportRenderer();

      final csv = await renderer.render(report, ReportFormat.csv);
      expect(csv.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      final text = utf8.decode(csv.sublist(3));
      expect(text, startsWith('Title,N\r\n"\'=HYPERLINK(""http://evil"")",1'));
      expect(text, contains('"Été, ""quoted""\n'));

      final docx = await renderer.render(report, ReportFormat.docx);
      final zip = ZipDecoder().decodeBytes(docx);
      final document = XmlDocument.parse(
        utf8.decode(zip.findFile('word/document.xml')!.content),
      );
      expect(document.innerText, contains('Équipe & <b>'));
      expect(document.findAllElements('w:tr'), hasLength(303));

      final pdf = await renderer.render(report, ReportFormat.pdf);
      expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
    });
  });
}
