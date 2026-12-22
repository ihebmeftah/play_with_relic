import '../../../core/network/api_exception.dart';
import '../../../core/network/paged_response.dart';
import '../models/department.dart';
import '../models/team_member.dart';
import '../models/team_requests.dart';
import 'team_api.dart';

/// Team use cases over [TeamApi]. Throws only [ApiException].
class TeamRepository {
  TeamRepository(this._api);

  final TeamApi _api;

  static const pageSize = 10;

  Future<PagedResponse<TeamMember>> members({
    int page = 1,
    int? departmentId,
  }) => _guard(
    () => _api.listMembers(
      page: page,
      pageSize: pageSize,
      departmentId: departmentId,
    ),
  );

  /// Up to 100 members (the API maximum), for pickers such as the
  /// project lead select.
  Future<List<TeamMember>> allMembers() =>
      _guard(() async => (await _api.listMembers(pageSize: 100)).data);

  Future<TeamMember> createMember(CreateMemberRequest request) =>
      _guard(() async => (await _api.createMember(request)).data);

  Future<TeamMember> updateMember(int id, UpdateMemberRequest request) =>
      _guard(() async => (await _api.updateMember(id, request)).data);

  Future<TeamMember> setMemberActive(int id, {required bool active}) => _guard(
    () async => (await _api.setMemberStatus(
      id,
      MemberStatusRequest(isActive: active),
    )).data,
  );

  Future<void> deleteMember(int id) => _guard(() => _api.deleteMember(id));

  Future<List<Department>> departments() =>
      _guard(() async => (await _api.listDepartments()).data);

  Future<Department> createDepartment(DepartmentRequest request) =>
      _guard(() async => (await _api.createDepartment(request)).data);

  Future<Department> updateDepartment(int id, DepartmentRequest request) =>
      _guard(() async => (await _api.updateDepartment(id, request)).data);

  Future<void> deleteDepartment(int id) =>
      _guard(() => _api.deleteDepartment(id));

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
