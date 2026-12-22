import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/task.dart';
import '../models/task_requests.dart';

part 'tasks_api.g.dart';

/// `/api/v1/tasks`: scoped to the caller's workspace (another admin's →
/// 404); writes need `tasks.*`, a member without `tasks.viewAll` gets only
/// their assigned tasks.
@RestApi()
abstract class TasksApi {
  factory TasksApi(Dio dio, {String? baseUrl}) = _TasksApi;

  /// Every matching task in board order (not paginated). A `projectId`
  /// that isn't the caller's → 404.
  @GET('/api/v1/tasks')
  Future<ApiResponse<List<Task>>> list({
    @Query('projectId') int? projectId,
    @Query('withoutProject') bool? withoutProject,
    @Query('search') String? search,
  });

  /// 422 field errors: title, description, status, priority, dueDate,
  /// projectId, assigneeId.
  @POST('/api/v1/tasks')
  Future<ApiResponse<Task>> create(@Body() TaskRequest body);

  @PATCH('/api/v1/tasks/{id}')
  Future<ApiResponse<Task>> update(
    @Path('id') int id,
    @Body() TaskRequest body,
  );

  /// Board drag and drop: `{status}` only.
  @PATCH('/api/v1/tasks/{id}')
  Future<ApiResponse<Task>> move(
    @Path('id') int id,
    @Body() TaskMoveRequest body,
  );

  @DELETE('/api/v1/tasks/{id}')
  Future<void> delete(@Path('id') int id);
}
