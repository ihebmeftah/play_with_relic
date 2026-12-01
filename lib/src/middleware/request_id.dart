import 'dart:math';

import 'package:relic/relic.dart';

/// Per-request ID, stored in Relic's request context.
/// ContextProperty instances must be created once, as globals.
final _requestIdProperty = ContextProperty<String>('requestId');

extension RequestIdX on Request {
  /// The request ID set by [requestId] middleware.
  String get requestId => _requestIdProperty.get(this);
}

final _random = Random();

String _generateId() =>
    List.generate(16, (_) => _random.nextInt(16).toRadixString(16)).join();

/// Assigns each request an ID (reuses an incoming `x-request-id` if present)
/// and echoes it back in the response headers.
Middleware requestId() {
  return (Handler next) {
    return (Request req) async {
      final incoming = req.headers['x-request-id'];
      final id = (incoming != null && incoming.isNotEmpty)
          ? incoming.first
          : _generateId();
      _requestIdProperty[req] = id;

      final result = await next(req);
      if (result is! Response) return result;
      return result.copyWith(
        headers: result.headers.transform((h) => h['x-request-id'] = [id]),
      );
    };
  };
}
