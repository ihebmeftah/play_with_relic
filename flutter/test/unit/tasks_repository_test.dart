import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/tasks/data/tasks_repository.dart';
import 'package:taskflow/features/tasks/models/task.dart';
import 'package:taskflow/features/tasks/models/task_requests.dart';

import '../support/fakes.dart';

void main() {
  late FakeTasksApi api;
  late TasksRepository repo;

  setUp(() {
    api = FakeTasksApi();
    repo = TasksRepository(api);
  });

  test('list sends the board filter; withoutProject only alone', () async {
    late Map<String, Object?> sent;
    api.onList = (query) async {
      sent = query;
      return ApiResponse(data: [task(1)]);
    };

    final result = await repo.list(
      filter: const TaskFilter(projectId: 7, search: '  logo '),
    );
    expect(sent, {'projectId': 7, 'withoutProject': null, 'search': 'logo'});
    expect(result.single.id, 1);

    await repo.list(
      filter: const TaskFilter(withoutProject: true, search: '  '),
    );
    expect(sent, {'projectId': null, 'withoutProject': true, 'search': null});
  });

  test('move sends only the status; edit sends every key', () async {
    final bodies = <Map<String, dynamic>>[];
    api.onPatch = (id, body) async {
      bodies.add(body);
      return ApiResponse(data: task(id, status: TaskStatus.done));
    };

    final moved = await repo.move(3, TaskStatus.done);
    expect(moved.status, TaskStatus.done);
    expect(bodies.last, {'status': 'done'});

    await repo.update(
      3,
      TaskRequest(title: 'X', dueDate: DateTime(2026, 2, 3)),
    );
    expect(bodies.last, {
      'title': 'X',
      'description': null,
      'status': 'todo',
      'priority': 'medium',
      'dueDate': '2026-02-03',
      'projectId': null,
      'assigneeId': null,
    });
  });

  test('fromForm maps "none" selects to null', () {
    final r = TaskRequest.fromForm({
      'title': '  Ship it ',
      'description': '   ',
      'status': TaskStatus.inReview,
      'projectId': 0,
      'assigneeId': 4,
    });
    expect(r.title, 'Ship it');
    expect(r.description, isNull);
    expect(r.status, TaskStatus.inReview);
    expect(r.projectId, isNull);
    expect(r.assigneeId, 4);
  });

  test('parses the API JSON, unknown enum values included', () {
    final t = Task.fromJson({
      'id': 1,
      'title': 'Design',
      'description': null,
      'status': 'blocked',
      'priority': 'urgent',
      'dueDate': '2026-03-31',
      'project': {'id': 7, 'name': 'Apollo'},
      'assignee': null,
      'createdAt': '2026-01-01T00:00:00Z',
      'updatedAt': null,
    });
    expect(t.status, TaskStatus.unknown);
    expect(t.priority, TaskPriority.urgent);
    expect(t.dueDate, DateTime(2026, 3, 31));
    expect(t.project?.name, 'Apollo');
  });

  test('errors become ApiException', () async {
    final options = RequestOptions(path: '/api/v1/tasks/9');
    api.onDelete = (_) async => throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 404,
        data: {
          'error': {'status': 404, 'message': 'Task 9 not found'},
        },
      ),
    );
    await expectLater(
      repo.delete(9),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.notFound,
        ),
      ),
    );

    api.onList = (_) async => throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    );
    await expectLater(
      repo.list(),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.network),
      ),
    );
  });
}
