import '../entities/account.dart';
import '../entities/account_ref.dart';
import '../entities/realtime_event.dart';
import '../entities/role.dart';
import '../repositories/user_repository.dart';
import 'realtime.dart';
import 'workspace.dart';

/// Online/offline rules, driven by the WebSocket hub: only existing,
/// active accounts may connect; a user's `lastSeenAt` is saved when they
/// connect and when they leave; the workspace hears every change. Knows
/// nothing about HTTP or sockets.
class PresenceService implements PresenceListener {
  PresenceService(
    this._workspace,
    this._users, {
    this._publisher = const NoopRealtimePublisher(),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final Workspace _workspace;
  final UserRepository _users;
  final RealtimePublisher _publisher;
  final DateTime Function() _now;

  @override
  Future<bool> canConnect(AccountRef account) async {
    final found = await _workspace.find(account);
    return found != null && isActiveAccount(found);
  }

  @override
  Future<void> connected(AccountRef account) => _changed(account, true);

  @override
  Future<void> disconnected(AccountRef account) => _changed(account, false);

  Future<void> _changed(AccountRef account, bool online) async {
    final found = await _workspace.find(account);
    if (found == null) return; // deleted meanwhile: nobody to tell
    final at = _now().toUtc();
    if (account.role == Role.user) await _users.touchLastSeen(account.id, at);
    final org = await _workspace.orgOf(account);
    _publisher.publish(
      PresenceChanged(
        account: account,
        online: online,
        lastSeenAt: account.role == Role.user ? at : null,
        audience: {
          for (final m in await _workspace.members(org))
            if (refOf(m) != account) refOf(m),
        },
      ),
    );
  }
}
