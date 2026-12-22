import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/paged_response.dart';
import '../models/department.dart';
import '../models/team_member.dart';
import '../models/team_requests.dart';

part 'team_api.g.dart';

/// `/api/v1/users` and `/api/v1/departments`. All **admin-only**, scoped
/// to the caller's own users/departments (another admin's → 404).
@RestApi()
abstract class TeamApi {
  factory TeamApi(Dio dio, {String? baseUrl}) = _TeamApi;

  // ---- members (users) ----

  /// Paginated: `pageSize` ≤ 100. 422 for an out-of-range page/pageSize.
  @GET('/api/v1/users')
  Future<PagedResponse<TeamMember>> listMembers({
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
    @Query('departmentId') int? departmentId,
  });

  /// 409 email in use; 422 field errors (name, email, password, departmentId).
  @POST('/api/v1/users')
  Future<ApiResponse<TeamMember>> createMember(
    @Body() CreateMemberRequest body,
  );

  @PATCH('/api/v1/users/{id}')
  Future<ApiResponse<TeamMember>> updateMember(
    @Path('id') int id,
    @Body() UpdateMemberRequest body,
  );

  /// `{isActive}` only. Deactivating logs the user out everywhere.
  @PATCH('/api/v1/users/{id}')
  Future<ApiResponse<TeamMember>> setMemberStatus(
    @Path('id') int id,
    @Body() MemberStatusRequest body,
  );

  @DELETE('/api/v1/users/{id}')
  Future<void> deleteMember(@Path('id') int id);

  // ---- departments ----

  /// All of the caller's departments, by name, with `userCount`.
  @GET('/api/v1/departments')
  Future<ApiResponse<List<Department>>> listDepartments();

  /// 409 duplicate name; 422 field errors (name, description).
  @POST('/api/v1/departments')
  Future<ApiResponse<Department>> createDepartment(
    @Body() DepartmentRequest body,
  );

  @PATCH('/api/v1/departments/{id}')
  Future<ApiResponse<Department>> updateDepartment(
    @Path('id') int id,
    @Body() DepartmentRequest body,
  );

  /// Its members are kept, without a department.
  @DELETE('/api/v1/departments/{id}')
  Future<void> deleteDepartment(@Path('id') int id);
}
