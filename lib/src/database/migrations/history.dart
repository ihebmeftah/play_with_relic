import 'package:orm/database.dart';
import 'package:orm/migration.dart';

import 'v001_initial.dart' as v001;
import 'v002_add_auth_to_users.dart' as v002;
import 'v003_split_admins_from_users.dart' as v003;
import 'v004_add_refresh_tokens.dart' as v004;
import 'v005_add_departments.dart' as v005;
import 'v006_add_projects.dart' as v006;
import 'v007_add_tasks.dart' as v007;
import 'v008_add_messages.dart' as v008;
import 'v009_add_user_status.dart' as v009;
import 'v010_add_sessions_and_avatars.dart' as v010;
import 'v011_add_user_permissions.dart' as v011;
import 'v012_add_attachments.dart' as v012;
import 'v013_add_meetings.dart' as v013;

/// Ordered, append-only migration history (PostgreSQL).
///
/// After changing `models/models.dart` + `make gen-orm`, draft the next step
/// with `make migration-draft V=14 NAME=add_x FROM=v013_add_meetings`
/// (FROM = the latest migration; see docs/database-migrations.md), review it,
/// and append it here. Never edit a migration that has already been applied.
final history = MigrationHistory(
  engine: Engine.postgresql,
  migrations: [
    v001.migration,
    v002.migration,
    v003.migration,
    v004.migration,
    v005.migration,
    v006.migration,
    v007.migration,
    v008.migration,
    v009.migration,
    v010.migration,
    v011.migration,
    v012.migration,
    v013.migration,
  ],
);
