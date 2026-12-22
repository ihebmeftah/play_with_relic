import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/paged_response.dart';
import '../models/project.dart';
import '../models/project_requests.dart';

part 'projects_api.g.dart';

/// `/api/v1/projects`: scoped to the caller's workspace (another admin's →
/// 404); writes need `projects.*`, a member without `projects.viewAll` gets
/// only the projects they lead or work on.
@RestApi()
abstract class ProjectsApi {
  factory ProjectsApi(Dio dio, {String? baseUrl}) = _ProjectsApi;

  /// Newest first. `status`/`priority` are enum names; `search` is a
  /// case-insensitive substring of the name. 422 for unknown values.
  @GET('/api/v1/projects')
  Future<PagedResponse<Project>> list({
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
    @Query('status') String? status,
    @Query('priority') String? priority,
    @Query('search') String? search,
  });

  /// 404 if missing or another admin's.
  @GET('/api/v1/projects/{id}')
  Future<ApiResponse<Project>> get(@Path('id') int id);

  /// 422 field errors: name, description, status, priority, startDate,
  /// dueDate (before startDate), departmentId, leadId.
  @POST('/api/v1/projects')
  Future<ApiResponse<Project>> create(@Body() ProjectRequest body);

  @PATCH('/api/v1/projects/{id}')
  Future<ApiResponse<Project>> update(
    @Path('id') int id,
    @Body() ProjectRequest body,
  );

  @DELETE('/api/v1/projects/{id}')
  Future<void> delete(@Path('id') int id);
}
