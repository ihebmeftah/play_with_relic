import 'package:orm/database.dart';
import 'package:orm/migration.dart';

import 'v001_initial.dart' as v001;
import 'v002_add_auth_to_users.dart' as v002;
import 'v003_split_admins_from_users.dart' as v003;
import 'v004_add_refresh_tokens.dart' as v004;

/// Ordered, append-only migration history (PostgreSQL).
///
/// After changing `models/models.dart` + `make gen-orm`, draft the next step
/// with `make migration-draft V=5 NAME=add_x FROM=v004_add_refresh_tokens`
/// (FROM = the latest migration; see docs/database-migrations.md), review it,
/// and append it here. Never edit a migration that has already been applied.
final history = MigrationHistory(
  engine: Engine.postgresql,
  migrations: [v001.migration, v002.migration, v003.migration, v004.migration],
);
