import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/auth_events.dart';
import 'package:taskflow/core/network/interceptors/auth_interceptor.dart';
import 'package:taskflow/core/network/token_refresher.dart';
import 'package:taskflow/core/storage/token_storage.dart';

import '../support/fakes.dart';

/// Answers requests from [handle]; records what was sent.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.handle);

  final (int, Object?) Function(RequestOptions o) handle;
  final sent = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    sent.add(options);
    final (status, body) = handle(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late TokenStorage tokens;
  late AuthEventBus events;
  late List<AuthEvent> emitted;
  late _ScriptedAdapter adapter;
  late Dio dio;

  /// [api] answers `/items` given the bearer token it received;
  /// [refresh] answers `/api/v1/auth/refresh`.
  void build({
    required (int, Object?) Function(String? bearer) api,
    (int, Object?) Function()? refresh,
  }) {
    adapter = _ScriptedAdapter(
      (o) => o.path == TokenRefresher.path
          ? refresh!()
          : api(o.headers['Authorization'] as String?),
    );
    final bare = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = adapter;
    final refresher = TokenRefresher(bare, tokens);
    dio = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(tokens, events, refresher));
  }

  const expired = (
    401,
    {
      'error': {'status': 401, 'message': 'Token expired'},
    },
  );
  (int, Object?) ok(String who) => (200, {'data': who});
  (int, Object?) refreshed() => (200, {'data': authTokenJson()});

  setUp(() async {
    tokens = memoryTokenStorage();
    await tokens.save(
      StoredTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      ),
    );
    events = AuthEventBus();
    emitted = [];
    events.stream.listen(emitted.add);
  });

  test('401 → refresh → retry with the new token', () async {
    build(
      api: (b) => b == 'Bearer new-access' ? ok('items') : expired,
      refresh: refreshed,
    );

    final res = await dio.get<Map<String, dynamic>>('/items');

    expect(res.data!['data'], 'items');
    final stored = await tokens.read();
    expect(stored?.accessToken, 'new-access');
    expect(stored?.refreshToken, 'new-refresh');
    final refreshCall = adapter.sent.singleWhere(
      (o) => o.path == TokenRefresher.path,
    );
    expect(refreshCall.data, {'refreshToken': 'old-refresh'});
    expect(refreshCall.headers.containsKey('Authorization'), isFalse);
    expect(emitted, isEmpty);
  });

  test('an upload is sent again after a refresh', () async {
    build(
      api: (b) => b == 'Bearer new-access' ? ok('saved') : expired,
      refresh: refreshed,
    );

    final res = await dio.post<Map<String, dynamic>>(
      '/items',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes([1, 2], filename: 'a.pdf'),
      }),
    );

    expect(res.data!['data'], 'saved');
    final retried = adapter.sent.last.data as FormData;
    expect(retried.files.single.value.filename, 'a.pdf');
  });

  test('refresh rejected → session expired, original error', () async {
    build(
      api: (_) => expired,
      refresh: () => (
        401,
        {
          'error': {'status': 401, 'message': 'Invalid refresh token'},
        },
      ),
    );

    await expectLater(
      dio.get<Object?>('/items'),
      throwsA(
        isA<DioException>().having(
          (e) => e.requestOptions.path,
          'path',
          '/items',
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(emitted, [AuthEvent.sessionExpired]);
  });

  test('refresh unreachable (offline) → error, session kept', () async {
    build(api: (_) => expired, refresh: refreshed);
    adapter = _ScriptedAdapter(
      (o) => throw DioException.connectionError(
        requestOptions: o,
        reason: 'offline',
      ),
    );
    final bare = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = adapter;
    dio = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = _ScriptedAdapter((_) => expired)
      ..interceptors.add(
        AuthInterceptor(tokens, events, TokenRefresher(bare, tokens)),
      );

    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);
    expect(emitted, isEmpty);
    expect((await tokens.read())?.refreshToken, 'old-refresh');
  });

  test('still 401 after the refresh → session expired, no loop', () async {
    build(api: (_) => expired, refresh: refreshed);
    await expectLater(dio.get<Object?>('/items'), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);
    expect(emitted, [AuthEvent.sessionExpired]);
    expect(
      adapter.sent.where((o) => o.path == TokenRefresher.path),
      hasLength(1),
    );
  });

  test('parallel 401s share a single refresh', () async {
    build(
      api: (b) => b == 'Bearer new-access' ? ok('items') : expired,
      refresh: refreshed,
    );

    final results = await Future.wait([
      dio.get<Map<String, dynamic>>('/items'),
      dio.get<Map<String, dynamic>>('/items'),
      dio.get<Map<String, dynamic>>('/items'),
    ]);

    expect(results.map((r) => r.data!['data']), everyElement('items'));
    expect(
      adapter.sent.where((o) => o.path == TokenRefresher.path),
      hasLength(1),
    );
  });

  test(
    '401 without a token sent (e.g. wrong login) is passed through',
    () async {
      await tokens.clear();
      build(api: (_) => expired);
      await expectLater(
        dio.get<Object?>('/items'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.sent, hasLength(1));
      expect(emitted, isEmpty);
    },
  );
}
