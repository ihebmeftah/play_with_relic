import 'dart:async';

/// Signals from the network layer to the session, without the network layer
/// depending on Riverpod or the auth feature.
enum AuthEvent {
  /// An authenticated request got 401: the token expired or was revoked.
  sessionExpired,
}

class AuthEventBus {
  final _controller = StreamController<AuthEvent>.broadcast();

  Stream<AuthEvent> get stream => _controller.stream;

  void emit(AuthEvent event) => _controller.add(event);

  Future<void> dispose() => _controller.close();
}
