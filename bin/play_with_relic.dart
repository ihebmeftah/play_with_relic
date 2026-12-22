import 'dart:io';

import 'package:play_with_relic/play_with_relic.dart';
import 'package:relic/relic.dart';

Future<void> main() async {
  final config = AppConfig.load();
  final db = config.database;

  final database = openDatabase(db);
  if (!await database.ping()) {
    stderr.writeln(
      '❌ Cannot reach PostgreSQL at ${db.host}:${db.port}/${db.name}. '
      'Is it running? Try: make db-up',
    );
    await database.close();
    exit(1);
  }
  await migrateDatabase(database);
  final adminStatus = await bootstrapAdmin(config, database);

  final Infrastructure infra;
  try {
    infra = await Infrastructure.connect(config.redis);
  } catch (e) {
    stderr.writeln(
      '❌ Cannot reach Redis at ${config.redis.url}. Is it running? '
      'Try: make db-up (or leave REDIS_URL empty to run without it)',
    );
    await database.close();
    exit(1);
  }

  final app = buildApp(config, database: database, infra: infra);
  final server = await app.serve(
    address: InternetAddress(config.host),
    port: config.port,
  );
  print('🚀 Server listening on http://${config.host}:${server.port}');
  print('🐘 PostgreSQL ${db.host}:${db.port}/${db.name}');
  print(
    infra.usesRedis
        ? '🧰 Redis ${config.redis.url} (cache, rate limits, realtime)'
        : '🧰 No REDIS_URL: cache and realtime in memory (one server only)',
  );
  print('🔐 $adminStatus');

  ProcessSignal.sigint.watch().first.then((_) async {
    print('Shutting down...');
    await app.close(grace: const Duration(seconds: 5));
    await infra.close();
    await database.close();
    exit(0);
  });
}
