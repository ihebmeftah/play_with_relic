import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/network/paged_response.dart';
import 'package:taskflow/features/auth/models/permission.dart';
import 'package:taskflow/features/team/data/team_repository.dart';
import 'package:taskflow/features/team/models/team_member.dart';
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

  test('permissions are sent only when given (admin)', () {
    final form = {
      'name': 'Ada',
      'email': 'a@x.io',
      'password': 'secret-pass',
      'departmentId': noDepartment,
    };
    expect(CreateMemberRequest.fromForm(form).toJson(), {
      'name': 'Ada',
      'email': 'a@x.io',
      'password': 'secret-pass',
      'departmentId': null,
    });
    expect(
      CreateMemberRequest.fromForm(
        form,
        permissions: {Permission.inbox, Permission.usersView},
      ).toJson()['permissions'],
      ['users.view', 'inbox'],
    );
    expect(
      UpdateMemberRequest.fromForm(form, permissions: {}).toJson(),
      containsPair('permissions', <String>[]),
    );
    expect(
      UpdateMemberRequest.fromForm(form).toJson().containsKey('permissions'),
      isFalse,
    );
  });

  test('setMemberActive PATCHes only isActive', () async {
    (int, Map<String, dynamic>)? sent;
    api.onStatus = (id, body) async {
      sent = (id, body.toJson());
      return ApiResponse(data: member(id, isActive: false));
    };
    final m = await repo.setMemberActive(3, active: false);
    expect(sent?.$1, 3);
    expect(sent?.$2, {'isActive': false});
    expect(m.isActive, isFalse);
  });

  test('member JSON carries status fields, with defaults', () {
    final full = TeamMember.fromJson({
      'id': 1,
      'name': 'Ada',
      'email': 'a@x.io',
      'adminId': 1,
      'createdAt': '2026-01-01T00:00:00Z',
      'isActive': false,
      'lastSeenAt': '2026-12-01T10:00:00Z',
      'online': true,
    });
    expect(full.isActive, isFalse);
    expect(full.permissions, isEmpty); // older API: no key
    expect(full.avatarUrl, isNull);
    expect(full.online, isTrue);
    expect(full.lastSeenAt, DateTime.utc(2026, 12, 1, 10));
    final old = TeamMember.fromJson({
      'id': 1,
      'name': 'Ada',
      'email': 'a@x.io',
      'adminId': 1,
      'createdAt': '2026-01-01T00:00:00Z',
    });
    expect(old.isActive, isTrue);
    expect(old.online, isFalse);
  });
}
