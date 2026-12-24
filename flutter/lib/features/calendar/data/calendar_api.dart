import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/calendar.dart';
import '../models/meeting_request.dart';

part 'calendar_api.g.dart';

/// `/api/v1/calendar` and `/api/v1/meetings`. Scheduling needs
/// `meetings.create`; only the organizer and the admin change a meeting.
@RestApi()
abstract class CalendarApi {
  factory CalendarApi(Dio dio, {String? baseUrl}) = _CalendarApi;

  /// Days `YYYY-MM-DD`, both included, at most 100. Meetings may fall just
  /// outside (the API doesn't know our time zone).
  @GET('/api/v1/calendar')
  Future<ApiResponse<CalendarData>> get({
    @Query('from') required String from,
    @Query('to') required String to,
  });

  /// Who can be invited.
  @GET('/api/v1/meetings/people')
  Future<ApiResponse<List<Person>>> people();

  /// 422 field errors: title, description, location, startsAt, endsAt,
  /// projectId, attendees.
  @POST('/api/v1/meetings')
  Future<ApiResponse<Meeting>> create(@Body() MeetingRequest body);

  @PATCH('/api/v1/meetings/{id}')
  Future<ApiResponse<Meeting>> update(
    @Path('id') int id,
    @Body() MeetingRequest body,
  );

  @DELETE('/api/v1/meetings/{id}')
  Future<void> delete(@Path('id') int id);
}
