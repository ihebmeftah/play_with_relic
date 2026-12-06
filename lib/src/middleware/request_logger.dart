import 'dart:io';

import 'package:relic/relic.dart';

/// Where log lines go (stdout by default; inject a list in tests).
typedef LogWriter = void Function(String line);

/// Pretty, one-line-per-request access log:
///
/// ```text
/// 14:03:22.481  GET     200 OK                 1.2ms  /api/v1/users           a1b2c3d4
/// 14:03:22.900  POST    201 Created           12.4ms  /api/v1/users           9f0e1d2c
/// 14:03:23.102  DELETE  404 Not Found          2.1ms  /api/v1/users/9         5b6a7c8d
/// 14:03:23.300  GET     500 Server Error     812.0ms  /api/v1/boom            0a1b2c3d
/// ```
///
/// Colors (when the terminal supports them): method by verb, status by class
/// (2xx green, 3xx cyan, 4xx yellow, 5xx red), slow requests in yellow/red.
/// Set the `NO_COLOR` env var (or pass `color: false`) for plain text.
///
/// Register it **first** in `app.dart` so it times the whole pipeline and
/// sees the final status and the `x-request-id` set by `requestId()`.
Middleware requestLogger({
  LogWriter? output,
  bool? color,
  Duration slow = const Duration(milliseconds: 500),
  DateTime Function() clock = DateTime.now,
}) {
  final write = output ?? stdout.writeln;
  final c = _Colors(
    color ??
        (stdout.supportsAnsiEscapes &&
            !Platform.environment.containsKey('NO_COLOR')),
  );

  String line(
    Request req,
    DateTime at,
    Duration took,
    int status, {
    String? requestId,
    Object? error,
  }) {
    final query = req.url.query.isEmpty ? '' : '?${req.url.query}';
    final path = '${req.url.path}$query';
    final parts = [
      c.dim(_time(at)),
      c.method(req.method.value, req.method.value.padRight(7)),
      c.status(status, '$status ${_reason(status)}'.padRight(18)),
      c.duration(took, slow, _duration(took).padLeft(8)),
      path.padRight(28),
      if (requestId != null) c.dim(requestId),
      if (error != null) c.red('✖ $error'),
    ];
    return parts.join('  ').trimRight();
  }

  return (Handler next) {
    return (Request req) async {
      final at = clock();
      final watch = Stopwatch()..start();
      try {
        final result = await next(req);
        if (result is Response) {
          write(
            line(
              req,
              at,
              watch.elapsed,
              result.statusCode,
              requestId: result.headers['x-request-id']?.firstOrNull,
            ),
          );
        } else {
          write(line(req, at, watch.elapsed, 101)); // WebSocket / hijack
        }
        return result;
      } catch (e) {
        // Only reached if something below errorHandler() escaped it.
        write(line(req, at, watch.elapsed, 500, error: e));
        rethrow;
      }
    };
  };
}

String _two(int n) => n.toString().padLeft(2, '0');

String _time(DateTime t) =>
    '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}.'
    '${t.millisecond.toString().padLeft(3, '0')}';

String _duration(Duration d) {
  final us = d.inMicroseconds;
  if (us < 1000) return '$usµs';
  if (us < 1000000) return '${(us / 1000).toStringAsFixed(1)}ms';
  return '${(us / 1000000).toStringAsFixed(2)}s';
}

String _reason(int status) => switch (status) {
  101 => 'Switching',
  200 => 'OK',
  201 => 'Created',
  204 => 'No Content',
  301 => 'Moved',
  304 => 'Not Modified',
  400 => 'Bad Request',
  401 => 'Unauthorized',
  403 => 'Forbidden',
  404 => 'Not Found',
  405 => 'Not Allowed',
  409 => 'Conflict',
  415 => 'Unsupported',
  422 => 'Unprocessable',
  429 => 'Too Many',
  500 => 'Server Error',
  503 => 'Unavailable',
  _ => '',
};

/// ANSI styling; every method returns the text unchanged when disabled.
class _Colors {
  const _Colors(this.enabled);

  final bool enabled;

  String _wrap(String code, String text) =>
      enabled ? '\x1B[${code}m$text\x1B[0m' : text;

  String dim(String t) => _wrap('2', t);
  String red(String t) => _wrap('31', t);

  String method(String verb, String text) => _wrap(switch (verb) {
    'GET' => '1;32', // bold green
    'POST' => '1;34', // bold blue
    'PUT' || 'PATCH' => '1;36', // bold cyan
    'DELETE' => '1;31', // bold red
    _ => '1;35', // bold magenta (OPTIONS, HEAD, ...)
  }, text);

  String status(int code, String text) => _wrap(switch (code) {
    >= 500 => '1;31',
    >= 400 => '33',
    >= 300 => '36',
    _ => '32',
  }, text);

  String duration(Duration d, Duration slow, String text) {
    if (d >= slow * 2) return _wrap('31', text);
    if (d >= slow) return _wrap('33', text);
    return dim(text);
  }
}
