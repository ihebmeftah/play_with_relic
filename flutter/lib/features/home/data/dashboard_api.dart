import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/dashboard.dart';

part 'dashboard_api.g.dart';

/// `GET /api/v1/dashboard` (both roles, scoped by permissions).
@RestApi()
abstract class DashboardApi {
  factory DashboardApi(Dio dio, {String? baseUrl}) = _DashboardApi;

  /// [today] = the user's calendar day (`YYYY-MM-DD`), so "overdue" and
  /// "due today" follow their time zone.
  @GET('/api/v1/dashboard')
  Future<ApiResponse<Dashboard>> get({@Query('today') String? today});
}
