import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/attachment.dart';

part 'attachments_api.g.dart';

/// Uploads and downloads. Give it the Dio with transfer timeouts
/// (`createDio(transfers: true)`).
@RestApi()
abstract class AttachmentsApi {
  factory AttachmentsApi(Dio dio, {String? baseUrl}) = _AttachmentsApi;

  /// Stages one file (≤ 25 MiB: 413 above; 422 `file` for a voice that
  /// isn't audio). Its id is then sent with a project, task or message.
  @POST('/api/v1/attachments')
  @MultiPart()
  Future<ApiResponse<Attachment>> upload(
    @Part(name: 'file') MultipartFile file, {
    @Part(name: 'kind') required String kind,
    @Part(name: 'durationMs') int? durationMs,
  });

  /// The bytes at an attachment's `url`.
  @GET('{url}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> download(@Path('url') String url);
}
