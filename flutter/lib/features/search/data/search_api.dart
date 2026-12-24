import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/api_response.dart';
import '../models/search_results.dart';

part 'search_api.g.dart';

/// `/api/v1/search`: only what the account can see.
@RestApi()
abstract class SearchApi {
  factory SearchApi(Dio dio, {String? baseUrl}) = _SearchApi;

  /// 422 over 100 characters.
  @GET('/api/v1/search')
  Future<ApiResponse<SearchResults>> search(@Query('q') String q);
}
