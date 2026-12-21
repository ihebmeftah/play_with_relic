import 'package:relic/relic.dart';

/// Minimal CORS middleware. Answers preflight (OPTIONS) requests directly
/// and adds `access-control-allow-origin` to every other response.
Middleware cors({
  String origin = '*',
  List<String> methods = const [
    'GET',
    'POST',
    'PUT',
    'PATCH',
    'DELETE',
    'OPTIONS',
  ],
  List<String> allowHeaders = const [
    'content-type',
    'authorization',
    'x-request-id',
  ],
}) {
  void apply(MutableHeaders h) {
    h['access-control-allow-origin'] = [origin];
    h['access-control-allow-methods'] = [methods.join(', ')];
    h['access-control-allow-headers'] = [allowHeaders.join(', ')];
  }

  return (Handler next) {
    return (Request req) async {
      if (req.method == Method.options) {
        return Response.noContent(headers: Headers.build(apply));
      }
      final result = await next(req);
      if (result is! Response) return result;
      return result.copyWith(headers: result.headers.transform(apply));
    };
  };
}
