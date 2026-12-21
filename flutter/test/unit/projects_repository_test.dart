import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/network/paged_response.dart';
import 'package:taskflow/features/projects/data/projects_repository.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/projects/models/project_requests.dart';

import '../support/fakes.dart';

void main() {
  late FakeProjectsApi api;
  late ProjectsRepository repo;

  setUp(() {
    api = FakeProjectsApi();
    repo = ProjectsRepository(api);
  });

  test('list sends page, filters as names and a trimmed search', () async {
    late Map<String, Object?> sent;
    api.onList = (query) async {
      sent = query;
      return PagedResponse(
        data: [project(3)],
        meta: const PageMeta(page: 2, pageSize: 12, total: 13, totalPages: 2),
      );
    };
    final result = await repo.list(
      page: 2,
      filter: const ProjectFilter(
        status: ProjectStatus.onHold,
        priority: ProjectPriority.urgent,
        search: '  apollo ',
      ),
    );
    expect(sent, {
      'page': 2,
      'pageSize': ProjectsRepository.pageSize,
      'status': 'onHold',
      'priority': 'urgent',
      'search': 'apollo',
    });
    expect(result.data.single.id, 3);

    await repo.list(filter: const ProjectFilter(search: '   '));
    expect(sent['search'], isNull);
    expect(sent['status'], isNull);
  });

  test('parses the API JSON, unknown enum values included', () {
    final p = Project.fromJson({
      'id': 1,
      'name': 'Apollo',
      'description': null,
      'status': 'archived',
      'priority': 'high',
      'startDate': '2026-01-10',
      'dueDate': null,
      'department': {'id': 2, 'name': 'Eng'},
      'lead': {'id': 3, 'name': 'Ada', 'email': 'ada@x.io'},
      'createdAt': '2026-01-01T00:00:00Z',
      'updatedAt': null,
    });
    expect(p.status, ProjectStatus.unknown);
    expect(p.priority, ProjectPriority.high);
    expect(p.startDate, DateTime(2026, 1, 10));
    expect(p.department?.name, 'Eng');
    expect(p.lead?.email, 'ada@x.io');
  });

  test('request sends every key, dates as YYYY-MM-DD, nulls to clear', () {
    final json = ProjectRequest.fromForm({
      'name': '  Apollo ',
      'description': '   ',
      'status': ProjectStatus.active,
      'priority': ProjectPriority.low,
      'startDate': DateTime(2026, 3, 5),
      'dueDate': null,
      'departmentId': noneSelected,
      'leadId': 4,
    }).toJson();
    expect(json, {
      'name': 'Apollo',
      'description': null,
      'status': 'active',
      'priority': 'low',
      'startDate': '2026-03-05',
      'dueDate': null,
      'departmentId': null,
      'leadId': 4,
    });
  });

  test('overdue only for open projects due before today', () {
    final today = DateTime(2026, 6, 10, 15);
    expect(project(1, dueDate: DateTime(2026, 6, 9)).isOverdue(today), isTrue);
    expect(
      project(1, dueDate: DateTime(2026, 6, 10)).isOverdue(today),
      isFalse,
    );
    expect(
      project(
        1,
        dueDate: DateTime(2026, 6, 1),
        status: ProjectStatus.completed,
      ).isOverdue(today),
      isFalse,
    );
  });

  test('create returns the data; 422 becomes ApiException', () async {
    api.onCreate = (body) async =>
        ApiResponse(data: project(9, name: body.name));
    expect((await repo.create(const ProjectRequest(name: 'X'))).name, 'X');

    final o = RequestOptions(path: '/api/v1/projects');
    api.onCreate = (_) async => throw DioException.badResponse(
      statusCode: 422,
      requestOptions: o,
      response: Response<Object?>(
        requestOptions: o,
        statusCode: 422,
        data: {
          'error': {
            'status': 422,
            'message': 'Validation failed',
            'details': {
              'dueDate': 'Due date must be on or after the start date',
            },
          },
        },
      ),
    );
    await expectLater(
      repo.create(const ProjectRequest(name: 'X')),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.validation)
            .having((e) => e.fieldErrors.keys, 'fields', contains('dueDate')),
      ),
    );
  });

  test('network failure becomes ApiErrorKind.network', () async {
    api.onDelete = (_) async => throw DioException.connectionError(
      requestOptions: RequestOptions(path: '/api/v1/projects/1'),
      reason: 'refused',
    );
    await expectLater(
      repo.delete(1),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.network),
      ),
    );
  });
}
