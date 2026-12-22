import 'dart:convert';

import 'package:relic/relic.dart';

/// Helpers for building JSON responses.
abstract final class JsonResponse {
  static Response ok(Object? data, {Headers? headers}) =>
      _json(200, data, headers: headers);

  static Response created(Object? data, {Headers? headers}) =>
      _json(201, data, headers: headers);

  static Response noContent() => Response.noContent();

  static Response error(
    int status,
    String message, {
    Object? details,
    Headers? headers,
  }) => _json(status, {
    'error': {'status': status, 'message': message, 'details': ?details},
  }, headers: headers);

  static Response _json(int status, Object? data, {Headers? headers}) =>
      Response(
        status,
        body: Body.fromString(jsonEncode(data), mimeType: MimeType.json),
        headers: headers,
      );
}
