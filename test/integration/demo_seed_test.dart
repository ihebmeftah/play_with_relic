import 'package:play_with_relic/play_with_relic.dart';
import 'package:play_with_relic/src/core/exceptions/app_exception.dart';
import 'package:test/test.dart';

/// `seedDemo` against the real test DB.
void main() {
  const config = AppConfig(auth: AuthConfig(bcryptCost: 4));
  late AppDatabase db;

  setUpAll(() async {
    db = openDatabase(AppConfig.load().database.forTests());
    await migrateDatabase(db);
  });
  setUp(
    () => db.session.run(
      'TRUNCATE refresh_tokens, users, admins RESTART IDENTITY CASCADE',
    ),
  );
  tearDownAll(() => db.close());

  test('creates the workspace once', () async {
    expect(await seedDemo(config, db), SeedOutcome.created);
    expect(await seedDemo(config, db), SeedOutcome.unchanged);

    expect(await db.admins.count(), 1);
    expect(await db.departments.count(), 5);
    final users = await db.users.all();
    expect(
      users.map((u) => u.email),
      unorderedEquals([for (var i = 1; i <= 5; i++) 'user$i@gmail.com']),
    );
    expect(users.map((u) => u.permissions).toSet(), hasLength(5));

    final projects = await db.projects.all();
    final tasks = await db.tasks.all();
    expect(projects, hasLength(4));
    for (final p in projects) {
      expect(tasks.where((t) => t.projectId == p.id), hasLength(10));
    }
    expect(tasks.where((t) => t.projectId == null), hasLength(10));

    final attendees = await db.meetingAttendees.all();
    expect(await db.meetings.count(), demoMeetings.length);
    expect(attendees.map((a) => a.isRequired).toSet(), {true, false});
  });

  test('a workspace seeded before meetings existed gets them', () async {
    await seedDemo(config, db);
    await db.session.run('DELETE FROM meetings');
    final user1 = (await db.users.all()).firstWhere(
      (u) => u.email == 'user1@gmail.com',
    );
    await db.users.update(user1.id, permissions: 'tasks.create');
    await db.users.delete(
      (await db.users.all()).firstWhere((u) => u.email == 'user5@gmail.com').id,
    );

    expect(await seedDemo(config, db), SeedOutcome.meetingsAdded);
    expect(await db.meetings.count(), demoMeetings.length);
    expect(await db.tasks.count(), 50);
    expect(
      (await db.users.get(user1.id))!.permissions,
      'tasks.create,meetings.create',
    );
    expect(await seedDemo(config, db), SeedOutcome.unchanged);
  });

  test('an email already in use: refused before any write', () async {
    await db.admins.create(
      name: 'Other',
      email: 'user3@gmail.com',
      passwordHash: 'x',
      createdAt: DateTime.now(),
    );
    await expectLater(seedDemo(config, db), throwsA(isA<ConflictException>()));
    expect(await db.admins.count(), 1);
    expect(await db.users.count(), 0);
  });
}
