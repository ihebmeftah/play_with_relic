import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/realtime_event.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/services/presence_service.dart';
import 'package:play_with_relic/src/services/realtime.dart';
import 'package:play_with_relic/src/services/workspace.dart';
import 'package:test/test.dart';

import '../support/fake_admin_repository.dart';
import '../support/fake_user_repository.dart';

class _Recorder implements RealtimePublisher {
  final events = <RealtimeEvent>[];

  @override
  void publish(RealtimeEvent event) => events.add(event);
}

void main() {
  late FakeUserRepository users;
  late _Recorder published;
  late PresenceService presence;
  late AccountRef boss;
  late AccountRef ada;
  late AccountRef bob;
  late AccountRef stranger;
  final now = DateTime.utc(2026, 12, 22, 10);

  setUp(() async {
    final admins = FakeAdminRepository();
    users = FakeUserRepository();
    published = _Recorder();
    presence = PresenceService(
      Workspace(admins, users),
      users,
      publisher: published,
      clock: () => now,
    );
    final a1 = await admins.create(
      name: 'B',
      email: 'b@x.io',
      passwordHash: 'h',
    );
    final a2 = await admins.create(
      name: 'O',
      email: 'o@x.io',
      passwordHash: 'h',
    );
    Future<AccountRef> member(String email, int org) async => AccountRef(
      role: Role.user,
      id: (await users.create(
        name: email,
        email: email,
        passwordHash: 'h',
        adminId: org,
      )).id,
    );
    boss = AccountRef(role: Role.admin, id: a1.id);
    ada = await member('ada@x.io', a1.id);
    bob = await member('bob@x.io', a1.id);
    stranger = await member('zed@x.io', a2.id);
  });

  test('a user going online/offline saves lastSeenAt and tells the '
      'workspace', () async {
    await presence.connected(ada);
    var event = published.events.single as PresenceChanged;
    expect(event.online, isTrue);
    expect(event.audience, {boss, bob}); // not Ada, not another workspace
    expect((await users.findById(ada.id))!.lastSeenAt, now);

    await presence.disconnected(ada);
    event = published.events.last as PresenceChanged;
    expect(event.online, isFalse);
    expect(event.lastSeenAt, now);
    expect(event.audience, isNot(contains(stranger)));
  });

  test('admins are announced without lastSeenAt', () async {
    await presence.connected(boss);
    final event = published.events.single as PresenceChanged;
    expect(event.lastSeenAt, isNull);
    expect(event.audience, {ada, bob});
  });

  test('only existing, active accounts may connect', () async {
    expect(await presence.canConnect(ada), isTrue);
    expect(await presence.canConnect(boss), isTrue);
    final user = (await users.findById(ada.id))!;
    await users.update(user.copyWith(isActive: false));
    expect(await presence.canConnect(ada), isFalse);
    expect(
      await presence.canConnect(const AccountRef(role: Role.user, id: 999)),
      isFalse,
    );
  });
}
