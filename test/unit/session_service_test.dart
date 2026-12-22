import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/realtime_event.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:play_with_relic/src/services/session_service.dart';
import 'package:test/test.dart';

import '../support/fake_session_repository.dart';

void main() {
  const ada = AccountRef(role: Role.user, id: 1);
  const root = AccountRef(role: Role.admin, id: 1);
  late FakeSessionRepository sessions;
  late _Hub hub;
  late SessionService service;

  setUp(() {
    sessions = FakeSessionRepository();
    hub = _Hub();
    service = SessionService(sessions, publisher: hub, presence: hub);
  });

  Future<int> open(AccountRef account, {DateTime? lastActiveAt}) async {
    final s = await sessions.create(
      account: account,
      expiresAt: DateTime.now().add(const Duration(days: 1)),
    );
    if (lastActiveAt != null) {
      sessions.put(s.copyWith(lastActiveAt: lastActiveAt));
    }
    return s.id;
  }

  test('list: only mine and active, current first, then recent', () async {
    final current = await open(ada, lastActiveAt: DateTime(2026, 1, 1));
    final older = await open(ada, lastActiveAt: DateTime(2026, 1, 2));
    final newer = await open(ada, lastActiveAt: DateTime(2026, 1, 3));
    final ended = await open(ada);
    await sessions.revoke(ended);
    final expired = await open(ada);
    sessions.put(sessions[expired].copyWith(expiresAt: DateTime(2020)));
    await open(root); // same id, other table
    hub.online.add(newer);

    final views = await service.list(ada, current);
    expect([for (final v in views) v.session.id], [current, newer, older]);
    expect([for (final v in views) v.current], [true, false, false]);
    expect([for (final v in views) v.online], [false, true, false]);
  });

  test('revoke ends another session and kicks its socket', () async {
    final current = await open(ada);
    final other = await open(ada);
    await service.revoke(ada, current, other);
    expect(sessions[other].revokedAt, isNotNull);
    expect(hub.events.first, isA<SessionsRevoked>());
    expect((hub.events.first as SessionsRevoked).sessionIds, {other});
    expect(
      (hub.events.last as SessionsChanged).reason,
      SessionsChangeReason.revoked,
    );
  });

  test('revoke: current is 400; unknown, foreign or ended are 404', () async {
    final current = await open(ada);
    final foreign = await open(root);
    final ended = await open(ada);
    await sessions.revoke(ended);
    expect(
      () => service.revoke(ada, current, current),
      throwsA(isA<BadRequestException>()),
    );
    for (final id in [99, foreign, ended]) {
      await expectLater(
        service.revoke(ada, current, id),
        throwsA(isA<NotFoundException>()),
      );
    }
    expect(sessions[foreign].revokedAt, isNull);
    expect(hub.events, isEmpty);
  });

  test('revokeOthers keeps the current one and counts', () async {
    final current = await open(ada);
    await open(ada);
    await open(ada);
    final foreign = await open(root);
    expect(await service.revokeOthers(ada, current), 2);
    expect(sessions[current].revokedAt, isNull);
    expect(sessions[foreign].revokedAt, isNull);
    expect(await service.revokeOthers(ada, current), 0);
    expect(hub.events, hasLength(2)); // only the first call published
  });
}

class _Hub implements RealtimePublisher, PresenceRegistry {
  final events = <RealtimeEvent>[];
  final online = <int>{};

  @override
  void publish(RealtimeEvent event) => events.add(event);

  @override
  bool isOnline(AccountRef account) => false;

  @override
  Set<int> onlineSessions(AccountRef account) => online;
}
