import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/report.dart';

part 'reports_api.g.dart';

/// `/api/v1/reports/:type`: only what the account can see; `team` needs a
/// `users.*` permission (403). Give it the Dio with transfer timeouts.
@RestApi()
abstract class ReportsApi {
  factory ReportsApi(Dio dio, {String? baseUrl}) = _ReportsApi;

  /// The content, for the screen. `utcOffset` = our minutes east of UTC.
  @GET('/api/v1/reports/{type}')
  Future<ApiResponse<Report>> preview(
    @Path('type') String type, {
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('projectId') int? projectId,
    @Query('utcOffset') required int utcOffset,
  });

  /// The same as a file made by the server (`csv`, `docx`, `pdf`).
  @GET('/api/v1/reports/{type}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> file(
    @Path('type') String type, {
    @Query('format') required String format,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('projectId') int? projectId,
    @Query('utcOffset') required int utcOffset,
  });
}
