import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/inbox.dart';

part 'inbox_api.g.dart';

/// `/api/v1/inbox`: any signed-in account. Contacts are the caller's
/// workspace (its admin + users); anyone else → 404.
@RestApi()
abstract class InboxApi {
  factory InboxApi(Dio dio, {String? baseUrl}) = _InboxApi;

  /// Every contact with last message + unread count, most recent first.
  @GET('/api/v1/inbox/conversations')
  Future<ApiResponse<List<Conversation>>> conversations();

  @GET('/api/v1/inbox/unread-count')
  Future<ApiResponse<UnreadCount>> unreadCount();

  /// Oldest first; `beforeId` loads older pages (`{data, meta.hasMore}`).
  @GET('/api/v1/inbox/conversations/{role}/{id}/messages')
  Future<MessagePage> messages(
    @Path('role') String role,
    @Path('id') int id, {
    @Query('beforeId') int? beforeId,
    @Query('limit') int? limit,
  });

  /// Deletes my own message for both sides; returns its marker.
  @DELETE('/api/v1/inbox/messages/{id}')
  Future<ApiResponse<Message>> deleteMessage(@Path('id') int id);

  /// 422 `body` (blank without files, or > 4000 chars); 409 a contact who
  /// can't be messaged.
  @POST('/api/v1/inbox/conversations/{role}/{id}/messages')
  Future<ApiResponse<Message>> send(
    @Path('role') String role,
    @Path('id') int id,
    @Body() SendMessageRequest body,
  );

  /// Marks the contact's messages as seen (sends them a receipt).
  @POST('/api/v1/inbox/conversations/{role}/{id}/read')
  Future<void> markRead(@Path('role') String role, @Path('id') int id);
}
