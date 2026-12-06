import 'dart:io';

import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/core/http/json_response.dart';
import 'package:play_with_relic/src/middleware/error_handler.dart';
import 'package:play_with_relic/src/middleware/request_id.dart';
import 'package:play_with_relic/src/middleware/request_logger.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

/// No database: serves a tiny app with the logger in front of dummy routes
/// and captures the log lines in a list.
void main() {
  late RelicApp app;
  late Uri base;
  late List<String> lines;
  final client = HttpClient();

  Future<void> serve({bool color = false}) async {
    lines = [];
    // Same shape as app.dart: global middleware on an outer app that
    // forwards everything to the router, so unmatched routes are logged too.
    final router = RelicRouter()
      ..get('/ok', (req) => JsonResponse.ok({'ok': true}))
      ..post('/items', (req) => JsonResponse.created({'id': 1}))
      ..get('/missing', (req) => throw const NotFoundException('nope'))
      ..get('/boom', (req) => throw StateError('kaboom'))
      ..fallback = respondWith((req) => JsonResponse.error(404, 'not found'));
    app = RelicApp()
      ..use('/', requestLogger(output: lines.add, color: color))
      ..use('/', requestId())
      ..use('/', errorHandler())
      ..any('/**', router.asHandler);
    final server = await app.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  }

  Future<void> send(String method, String path) async {
    final req = await client.openUrl(method, base.resolve(path));
    req.headers.set('x-request-id', 'req-123');
    final res = await req.close();
    await res.drain<void>();
  }

  tearDown(() => app.close());
  tearDownAll(() => client.close(force: true));

  test('logs time, method, status, duration, path and request id', () async {
    await serve();
    await send('GET', '/ok?page=2');
    expect(lines, hasLength(1));
    expect(
      lines.single,
      matches(
        RegExp(
          r'^\d\d:\d\d:\d\d\.\d{3}  GET +200 OK +[\d.]+(µs|ms|s)  '
          r'/ok\?page=2 +req-123$',
        ),
      ),
    );
  });

  test('shows the reason phrase for each status', () async {
    await serve();
    await send('POST', '/items');
    await send('GET', '/missing');
    await send('GET', '/boom');
    await send('GET', '/nope');
    expect(lines[0], matches(RegExp(r'POST +201 Created')));
    expect(lines[1], matches(RegExp(r'GET +404 Not Found')));
    expect(lines[2], matches(RegExp(r'GET +500 Server Error')));
    expect(lines[3], contains('404 Not Found')); // unmatched route
  });

  test('plain text when color is off, ANSI codes when on', () async {
    await serve();
    await send('GET', '/ok');
    expect(lines.single, isNot(contains('\x1B[')));
    await app.close();

    await serve(color: true);
    await send('GET', '/ok');
    expect(lines.single, contains('\x1B[1;32mGET')); // green GET
    expect(lines.single, contains('\x1B[32m200 OK')); // green 2xx
  });

  test('colors 4xx yellow and 5xx red', () async {
    await serve(color: true);
    await send('GET', '/missing');
    await send('GET', '/boom');
    expect(lines[0], contains('\x1B[33m404'));
    expect(lines[1], contains('\x1B[1;31m500'));
  });
}
