import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/home/data/dashboard_repository.dart';
import 'package:taskflow/features/home/models/dashboard.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/tasks/models/task.dart';

import '../support/fakes.dart';

void main() {
  late FakeDashboardApi api;
  late DashboardRepository repo;

  setUp(() {
    api = FakeDashboardApi();
    repo = DashboardRepository(api);
  });

  test('sends the local day; parses the overview', () async {
    String? sent;
    api.onGet = (today) async {
      sent = today;
      return ApiResponse(
        data: Dashboard.fromJson({
          'today': '2026-03-04',
          'scope': {'tasks': 'assigned', 'projects': 'all'},
          'tasks': {
            'total': 3,
            'byStatus': {'todo': 2, 'done': 1, 'newColumn': 9},
            'overdue': 1,
            'dueToday': 0,
            'dueThisWeek': 2,
            'completedThisWeek': 1,
          },
          'projects': {
            'total': 1,
            'byStatus': {'active': 1},
          },
          'focus': [
            {
              'id': 4,
              'title': 'Ship',
              'status': 'todo',
              'priority': 'urgent',
              'dueDate': '2026-03-03',
              'project': {'id': 2, 'name': 'Web'},
              'createdAt': '2026-01-01T00:00:00Z',
            },
          ],
          'activeProjects': [
            {
              'id': 2,
              'name': 'Web',
              'status': 'paused', // unknown → tolerated
              'priority': 'high',
              'dueDate': null,
              'taskCount': 4,
              'doneCount': 1,
            },
          ],
          'team': null,
        }),
      );
    };

    final d = await repo.load(now: DateTime(2026, 3, 4, 23, 30));
    expect(sent, '2026-03-04');
    expect(d.allTasks, isFalse);
    expect(d.allProjects, isTrue);
    expect(d.tasks.count(TaskStatus.todo), 2);
    expect(d.tasks.count(TaskStatus.inReview), 0);
    expect(d.projects.count(ProjectStatus.active), 1);
    expect(d.focus.single.priority, TaskPriority.urgent);
    expect(d.focus.single.project?.name, 'Web');
    expect(d.activeProjects.single.status, ProjectStatus.unknown);
    expect(d.activeProjects.single.progress, 0.25);
    expect(d.team, isNull);
  });

  test('errors become ApiException', () async {
    api.onGet = (_) async => throw DioException(
      requestOptions: RequestOptions(path: '/api/v1/dashboard'),
      type: DioExceptionType.connectionError,
    );
    await expectLater(repo.load(), throwsA(isA<ApiException>()));
  });
}
