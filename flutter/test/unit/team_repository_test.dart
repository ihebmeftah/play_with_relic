import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/paged_response.dart';
import 'package:taskflow/features/team/data/team_repository.dart';
import 'package:taskflow/features/team/models/team_requests.dart';

import '../support/fakes.dart';

void main() {
  late FakeTeamApi api;
  late TeamRepository repo;

  setUp(() {
    api = FakeTeamApi();
    repo = TeamRepository(api);
  });

  test('members passes page, page size and filter; returns meta', () async {
    late (int, int, int?) sent;
    api.onList = (page, size, dept) async {
      sent = (page, size, dept);
      return PagedResponse(
        data: [member(11)],
        meta: const PageMeta(page: 2, pageSize: 10, total: 11, totalPages: 2),
      );
    };
    final result = await repo.members(page: 2, departmentId: 3);
    expect(sent, (2, TeamRepository.pageSize, 3));
    expect(result.data.single.id, 11);
    expect(result.meta.hasNext, isFalse);
    expect((result.meta.firstItem, result.meta.lastItem), (11, 11));
  });

  test('422 surfaces field errors as ApiException', () async {
    final o = RequestOptions(path: '/api/v1/users');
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
            'details': {'departmentId': 'Department 9 not found'},
          },
        },
      ),
    );
    await expectLater(
      repo.createMember(
        const CreateMemberRequest(
          name: 'A',
          email: 'a@x.io',
          password: 'pass-1234',
          departmentId: 9,
        ),
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.validation)
            .having((e) => e.fieldErrors.keys, 'fields', ['departmentId']),
      ),
    );
  });

  test('network error → ApiException.network', () async {
    api.onList = (_, _, _) async => throw DioException.connectionError(
      requestOptions: RequestOptions(path: '/api/v1/users'),
      reason: 'offline',
    );
    await expectLater(
      repo.members(),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.network),
      ),
    );
  });

  test('request bodies: null clears, blank password is left out', () {
    expect(
      UpdateMemberRequest.fromForm({
        'name': ' Ada ',
        'email': 'a@x.io',
        'password': '',
        'departmentId': noDepartment,
      }).toJson(),
      {'name': 'Ada', 'email': 'a@x.io', 'departmentId': null},
    );
    expect(
      DepartmentRequest.fromForm({'name': 'Eng', 'description': '  '}).toJson(),
      {'name': 'Eng', 'description': null},
    );
  });
}
