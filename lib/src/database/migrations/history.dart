import 'package:orm/database.dart';
import 'package:orm/migration.dart';

import 'v001_initial.dart' as v001;
import 'v002_add_auth_to_users.dart' as v002;

/// Ordered, append-only migration history (PostgreSQL).
///
/// After changing `models/models.dart` + `make gen-orm`, draft the next step
/// with `make migration-draft V=2 NAME=add_x FROM=v001_initial`, review it,
/// and append it here. Never edit a migration that has already been applied.
final history = MigrationHistory(
  engine: Engine.postgresql,
  migrations: [v001.migration, v002.migration],
);
