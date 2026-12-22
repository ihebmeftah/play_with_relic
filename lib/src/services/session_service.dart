import '../core/exceptions/app_exception.dart';
import '../entities/account_ref.dart';
import '../entities/realtime_event.dart';
import '../entities/session.dart';
import '../repositories/session_repository.dart';
import 'realtime.dart';

/// A session as its owner sees it in their settings.
typedef SessionView = ({Session session, bool current, bool online});

/// The caller's signed-in devices: list them, sign one out, or sign out
/// every other one. A session ended here loses access at its next request
/// (`AuthService.ensureActive`), its refresh token stops working, and its
/// realtime socket is closed at once. Knows nothing about HTTP.
class SessionService {
  SessionService(
    this._sessions, {
    this._publisher = const NoopRealtimePublisher(),
    this._presence = const NoPresence(),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final SessionRepository _sessions;
  final RealtimePublisher _publisher;
  final PresenceRegistry _presence;
  final DateTime Function() _now;

  /// [me]'s active sessions: [currentSessionId] first, then the most
  /// recently active.
  Future<List<SessionView>> list(AccountRef me, int currentSessionId) async {
    final online = _presence.onlineSessions(me);
    final views = [
      for (final s in await _sessions.findActive(me, _now()))
        (
          session: s,
          current: s.id == currentSessionId,
          online: online.contains(s.id),
        ),
    ];
    views.sort((a, b) {
      if (a.current != b.current) return a.current ? -1 : 1;
      return b.session.lastActiveAt.compareTo(a.session.lastActiveAt);
    });
    return views;
  }

  /// Signs session [id] out (force logout of another device). 404 if it
  /// isn't one of [me]'s active sessions; 400 for the current one (that is
  /// what sign-out is for).
  Future<void> revoke(AccountRef me, int currentSessionId, int id) async {
    if (id == currentSessionId) {
      throw const BadRequestException(
        'Use sign out to end the current session',
      );
    }
    final session = await _sessions.findById(id);
    if (session == null ||
        session.account != me ||
        !session.isActiveAt(_now()) ||
        !await _sessions.revoke(id)) {
      throw NotFoundException('Session $id not found');
    }
    _ended(me, {id});
  }

  /// Signs out every session of [me] except [currentSessionId]. Returns
  /// how many were ended.
  Future<int> revokeOthers(AccountRef me, int currentSessionId) async {
    final ids = await _sessions.revokeAll(me, keep: currentSessionId);
    _ended(me, ids.toSet());
    return ids.length;
  }

  void _ended(AccountRef me, Set<int> ids) {
    if (ids.isEmpty) return;
    _publisher
      ..publish(SessionsRevoked(me, ids))
      ..publish(SessionsChanged(me, reason: SessionsChangeReason.revoked));
  }
}
