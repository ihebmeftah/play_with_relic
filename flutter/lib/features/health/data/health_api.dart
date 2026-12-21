import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/network/interceptors/auth_interceptor.dart';
import '../models/health_status.dart';

part 'health_api.g.dart';

/// `GET /health`: public, outside `/api/v1`, no `{"data"}` envelope.
@RestApi()
abstract class HealthApi {
  factory HealthApi(Dio dio, {String? baseUrl}) = _HealthApi;

  @GET('/health')
  @Extra({AuthInterceptor.authKey: false})
  Future<HealthStatus> check();
}
