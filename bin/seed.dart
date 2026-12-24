import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';

/// `make seed`: fills the development database with the demo workspace.
Future<void> main() async {
  final config = AppConfig.load();
  final db = config.database;
  final database = openDatabase(db);
  try {
    if (!await database.ping()) {
      stderr.writeln(
        '❌ Cannot reach PostgreSQL at ${db.host}:${db.port}/${db.name}. '
        'Is it running? Try: make db-up',
      );
      exitCode = 1;
      return;
    }
    await migrateDatabase(database);
    switch (await seedDemo(config, database)) {
      case SeedOutcome.unchanged:
        print('✅ $demoAdminEmail already exists in ${db.name}: no change');
        return;
      case SeedOutcome.meetingsAdded:
        print('🌱 Added the demo meetings to $demoAdminEmail in ${db.name}');
        return;
      case SeedOutcome.created:
    }
    print('🌱 Demo workspace created in ${db.name}');
    print('   $demoAdminEmail (admin)');
    for (final u in demoUsers) {
      print('   ${u.email}');
    }
    print('   Password for all: $demoPassword');
  } finally {
    await database.close();
  }
}
