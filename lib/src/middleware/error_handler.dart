import 'dart:io';

import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/json_response.dart';

/// Converts thrown exceptions into JSON error responses.
///
/// - [AppException]   → its status code (429 adds `Retry-After`)
/// - [FormatException] (e.g. a typed path param like `/users/abc`) → 400
/// - [FormException] (multipart/form parsing) → its status (400/413/415)
/// - [MaxBodySizeExceeded] → 413
/// - anything else    → 500 (details logged, not leaked)
Middleware errorHandler() {
  return (Handler next) {
    return (Request req) async {
      try {
        return await next(req);
      } on TooManyRequestsException catch (e) {
        return JsonResponse.error(
          e.statusCode,
          e.message,
          details: e.details,
          headers: Headers.build(
            (h) => h['retry-after'] = ['${e.retryAfterSeconds}'],
          ),
        );
      } on AppException catch (e) {
        return JsonResponse.error(e.statusCode, e.message, details: e.details);
      } on FormException catch (e) {
        return JsonResponse.error(e.statusCode, e.message);
      } on MaxBodySizeExceeded {
        return JsonResponse.error(413, 'Request body is too large');
      } on FormatException catch (e) {
        return JsonResponse.error(400, 'Malformed request: ${e.message}');
      } catch (e, st) {
        stderr.writeln(
          'Unhandled error on ${req.method.value} ${req.url}: $e\n$st',
        );
        return JsonResponse.error(500, 'Internal server error');
      }
    };
  };
}
