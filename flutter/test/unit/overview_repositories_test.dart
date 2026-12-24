import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/calendar/data/calendar_api.dart';
import 'package:taskflow/features/calendar/data/calendar_repository.dart';
import 'package:taskflow/features/calendar/models/calendar.dart';
import 'package:taskflow/features/calendar/models/meeting_request.dart';
import 'package:taskflow/features/inbox/models/inbox.dart' show AccountRef;
import 'package:taskflow/features/reports/data/reports_api.dart';
import 'package:taskflow/features/reports/data/reports_repository.dart';
import 'package:taskflow/features/reports/models/report.dart';
import 'package:taskflow/features/reports/views/reports_screen.dart';
import 'package:taskflow/features/search/data/search_api.dart';
import 'package:taskflow/features/search/data/search_repository.dart';

import '../support/fakes.dart';

/// Answers every request with [status] and [body] (JSON, or raw bytes).
class _Adapter implements HttpClientAdapter {
  int status = 200;
  Object body = const <String, dynamic>{};
  late RequestOptions sent;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    sent = options;
    if (body case final Uint8List bytes) {
      return ResponseBody.fromBytes(bytes, status);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter http;
  late Dio dio;

  setUp(() {
    http = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = http;
  });

  final personJson = {
    'role': 'user',
    'id': 5,
    'name': 'Bea Ray',
    'email': 'bea@x.io',
    'avatarUrl': null,
  };
  final meetingJson = {
    'id': 3,
    'title': 'Sync',
    'startsAt': '2026-03-04T09:00:00.000Z',
    'endsAt': '2026-03-04T10:00:00.000Z',
    'project': {'id': 1, 'name': 'Apollo'},
    'organizer': personJson,
    'attendees': [
      {'person': personJson, 'required': false},
    ],
    'canEdit': true,
    'createdAt': '2026-03-01T09:00:00.000Z',
  };

  group('calendar', () {
    test('sends both days; reads meetings in local time', () async {
      http.body = {
        'data': {
          'projects': [
            {
              'id': 1,
              'name': 'Apollo',
              'status': 'active',
              'priority': 'high',
              'startDate': '2026-03-02',
              'dueDate': null,
            },
          ],
          'tasks': <Object>[],
          'meetings': [meetingJson],
        },
      };
      final data = await CalendarRepository(CalendarApi(dio))
          .load(DateTime(2026, 2, 23), DateTime(2026, 4, 5));

      expect(http.sent.queryParameters, {
        'from': '2026-02-23',
        'to': '2026-04-05',
      });
      final m = data.meetings.single;
      expect(m.startsAt.isUtc, isFalse);
      expect(m.startsAt.toUtc(), DateTime.utc(2026, 3, 4, 9));
      expect(m.attendees.single.required, isFalse);
      expect(m.organizer!.initials, 'BR');
      expect(data.on(DateTime(2026, 3, 2)).single, isA<ProjectEntry>());
    });

    test('update sends every key, times in UTC and the people', () async {
      http.body = {'data': meetingJson};
      final start = DateTime(2026, 3, 4, 9);
      await CalendarRepository(CalendarApi(dio)).update(
        3,
        MeetingRequest(
          title: 'Sync',
          startsAt: start,
          endsAt: start.add(const Duration(minutes: 30)),
          attendees: {
            const AccountRef(role: UserRole.user, id: 5): true,
            const AccountRef(role: UserRole.admin, id: 1): false,
          },
        ),
      );
      expect(http.sent.method, 'PATCH');
      expect(http.sent.path, '/api/v1/meetings/3');
      expect(http.sent.data, {
        'title': 'Sync',
        'description': null,
        'location': null,
        'startsAt': start.toUtc().toIso8601String(),
        'endsAt': start
            .add(const Duration(minutes: 30))
            .toUtc()
            .toIso8601String(),
        'projectId': null,
        'attendees': [
          {'role': 'user', 'id': 5, 'required': true},
          {'role': 'admin', 'id': 1, 'required': false},
        ],
      });
    });

    test('errors become ApiException', () async {
      http
        ..status = 422
        ..body = {
          'error': {
            'status': 422,
            'message': 'Invalid',
            'details': {'attendees': 'Unknown person'},
          },
        };
      await expectLater(
        CalendarRepository(CalendarApi(dio)).people(),
        throwsA(
          isA<ApiException>().having((e) => e.fieldErrors, 'fields', {
            'attendees': 'Unknown person',
          }),
        ),
      );
    });

    test('groups by local day; a meeting over midnight is on both', () {
      final late = DateTime(2026, 3, 4, 23);
      final data = CalendarData(
        tasks: [task(1, dueDate: DateTime.utc(2026, 3, 4))],
        meetings: [
          meeting(
            2,
            title: 'Late',
            startsAt: late,
            length: const Duration(hours: 2),
          ),
          // Ends at midnight: not on the next day.
          meeting(1, title: 'Early', startsAt: DateTime(2026, 3, 4, 8)),
          meeting(3, title: 'Eve', startsAt: DateTime(2026, 3, 5, 23)),
        ],
      );
      List<String> on(int day) => [
        for (final e in data.on(DateTime(2026, 3, day))) e.title,
      ];
      expect(on(4), ['Early', 'Late', 'Task 1']);
      expect(on(5), ['Late', 'Eve']);
      expect(on(6), isEmpty);
    });

    test('the grid is six weeks from a Monday', () {
      for (var m = 1; m <= 12; m++) {
        final days = monthGrid(DateTime(2026, m));
        expect(days.length, 42);
        expect(days.first.weekday, DateTime.monday);
        expect(days.take(7), contains(DateTime(2026, m)));
        expect(days.toSet().length, 42);
        expect(days.every((d) => d.hour == 0), isTrue);
      }
    });
  });

  test('search reads every group', () async {
    http.body = {
      'data': {
        'tasks': <Object>[],
        'projects': [
          {'id': 1, 'name': 'Apollo', 'status': 'active', 'priority': 'low'},
        ],
        'people': [
          {'person': personJson, 'canMessage': true},
        ],
        'meetings': [meetingJson],
      },
    };
    final results = await SearchRepository(SearchApi(dio)).search('ap');
    expect(http.sent.queryParameters, {'q': 'ap'});
    expect(
      [for (final (title, _) in results.groups) title],
      ['Projects', 'Meetings', 'People'],
    );
    expect(results.people.single.canMessage, isTrue);
  });

  group('reports', () {
    final query = ReportQuery(
      type: ReportType.meetings,
      from: DateTime(2026, 3),
      projectId: 4,
    );

    test('preview sends the filters', () async {
      http.body = {
        'data': {
          'type': 'meetings',
          'title': 'Meetings',
          'subtitle': 'From 1 Mar',
          'generatedAt': '2026-03-01T00:00:00Z',
          'summary': [
            {'label': 'Meetings', 'value': '1'},
          ],
          'columns': [
            {'label': 'Title', 'flex': 4, 'numeric': false},
          ],
          'rows': [
            ['Sync'],
          ],
        },
      };
      final report = await ReportsRepository(ReportsApi(dio)).preview(query);
      expect(http.sent.path, '/api/v1/reports/meetings');
      expect(http.sent.queryParameters, {
        'from': '2026-03-01',
        'projectId': 4,
        'utcOffset': DateTime.now().timeZoneOffset.inMinutes,
      });
      expect(report.rows, [
        ['Sync'],
      ]);
    });

    test('file returns the bytes', () async {
      http.body = Uint8List.fromList([37, 80, 68, 70]);
      final bytes = await ReportsRepository(ReportsApi(dio))
          .file(query, ReportFormat.pdf);
      expect(http.sent.queryParameters['format'], 'pdf');
      expect(bytes, [37, 80, 68, 70]);
    });

    test('periods cover whole months and years', () {
      final now = DateTime(2026, 1, 31);
      expect(ReportPeriod.thisMonth.range(now), (
        DateTime(2026),
        DateTime(2026, 1, 31),
      ));
      expect(ReportPeriod.lastMonth.range(now), (
        DateTime(2025, 12),
        DateTime(2025, 12, 31),
      ));
      expect(ReportPeriod.all.range(now), (null, null));
    });
  });
}
