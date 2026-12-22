import 'dart:async';
import 'dart:io';

import 'package:dart_valkey/dart_valkey.dart';

import '../../config/app_config.dart';

/// The app's Redis command connection (one pipelined socket, reconnects by
/// itself) plus factory for pub/sub connections.
///
/// The client library pairs replies with commands in order. A command that
/// times out leaves its reply in flight, which would then be read as the
/// next command's reply: after any timeout the client is thrown away and a
/// fresh one is connected, so replies can never get mixed up.
class RedisConnection {
  RedisConnection._(this.url, this._client);

  final RedisUrl url;
  ValkeyCommandClient _client;
  var _closed = false;

  static const commandTimeout = Duration(seconds: 2);

  /// Connects to [url]. Throws if the server can't be reached or refuses
  /// the credentials.
  static Future<RedisConnection> open(RedisUrl url) async {
    final connection = RedisConnection._(url, _newClient(url));
    await connection._client.connect();
    if (!await connection.ping()) {
      await connection.close();
      throw SocketException('Cannot reach Redis at $url');
    }
    return connection;
  }

  static ValkeyCommandClient _newClient(RedisUrl url) => ValkeyCommandClient(
    host: url.host,
    port: url.port,
    db: url.db,
    username: url.username,
    password: url.password,
    secure: url.secure,
    connectionTimeout: const Duration(seconds: 3),
    // Keep retrying (backoff up to 30 s) while Redis is away.
    maxReconnectAttempts: 1 << 30,
    commandTimeout: commandTimeout,
  );

  /// A dedicated connection for SUBSCRIBE (it can't run other commands).
  Future<ValkeySubscriptionClient> subscriber() async {
    final client = ValkeySubscriptionClient(
      host: url.host,
      port: url.port,
      username: url.username,
      password: url.password,
      secure: url.secure,
      connectionTimeout: const Duration(seconds: 3),
      maxReconnectAttempts: 1 << 30,
    );
    await client.connect();
    return client;
  }

  /// Runs [command]; on a timeout, replaces the client (see class doc) and
  /// rethrows.
  Future<T> run<T>(
    Future<T> Function(ValkeyCommandClient client) command,
  ) async {
    final client = _client;
    try {
      return await command(client);
    } on TimeoutException {
      if (!_closed && identical(client, _client)) {
        _client = _newClient(url);
        unawaited(client.close().catchError((Object _) {}));
        unawaited(_client.connect());
      }
      rethrow;
    }
  }

  Future<bool> ping() async {
    try {
      return await run((c) => c.ping());
    } catch (_) {
      return false;
    }
  }

  /// Deletes every key of the selected database (integration tests only).
  Future<void> flushDatabase() => run((c) => c.execute(_FlushDb()));

  Future<void> close() async {
    _closed = true;
    await _client.close();
  }
}

final class _FlushDb extends ValkeyCommand<bool> {
  @override
  List<String> get commandParts => const ['FLUSHDB'];

  @override
  bool parse(dynamic data) => data == 'OK';
}
