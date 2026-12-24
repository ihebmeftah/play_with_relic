// GENERATED CODE - DO NOT MODIFY BY HAND.
// Regenerate with dart run bin/orm.dart generate.

import 'package:orm/database.dart';
import 'package:orm/migration.dart' show freezeSnapshot;
import 'package:orm/query.dart';
import 'package:orm/schema.dart';

import "../models/models.dart"
    as models
    show
        AdminRow,
        UserRow,
        RefreshTokenRow,
        SessionRow,
        DepartmentRow,
        ProjectRow,
        TaskRow,
        MessageRow,
        AttachmentRow,
        MeetingRow,
        MeetingAttendeeRow;

const _absent = Object();
bool _provided(Object? value) => !identical(value, _absent);
num _number(Object? value) => value as num;

Database _openDatabase(Driver driver, {DatabaseObserver? onEvent}) {
  freezeSnapshot(
    SchemaSnapshot(
      engine: driver.engine,
      tables: const [
        _adminsDefinition,
        _usersDefinition,
        _refreshTokensDefinition,
        _sessionsDefinition,
        _departmentsDefinition,
        _projectsDefinition,
        _tasksDefinition,
        _messagesDefinition,
        _attachmentsDefinition,
        _meetingsDefinition,
        _meetingAttendeesDefinition,
      ],
    ),
  );
  return openDatabase(driver, observer: onEvent);
}

/// Owns the supplied driver. Close it after completing all database work.
///
/// Validates every model against the driver's engine before taking ownership.
/// If construction fails, the caller retains the driver; no SQL is executed.
final class AppDatabase {
  AppDatabase(Driver driver, {DatabaseObserver? onEvent})
    : _database = _openDatabase(driver, onEvent: onEvent);
  final Database _database;

  /// The owned runtime for migrations and raw database operations.
  ///
  /// This shares the supplied driver and lifecycle with the generated client.
  /// Close the generated client after all work; do not wrap its driver again.
  Database get database => _database;

  /// Raw execution and generated tables in the database's root scope.
  late final AppSession session = AppSession._(_database.session);

  /// Typed access to admins.
  AdminRowTable get admins => session.admins;

  /// Typed access to users.
  UserRowTable get users => session.users;

  /// Typed access to refresh_tokens.
  RefreshTokenRowTable get refreshTokens => session.refreshTokens;

  /// Typed access to sessions.
  SessionRowTable get sessions => session.sessions;

  /// Typed access to departments.
  DepartmentRowTable get departments => session.departments;

  /// Typed access to projects.
  ProjectRowTable get projects => session.projects;

  /// Typed access to tasks.
  TaskRowTable get tasks => session.tasks;

  /// Typed access to messages.
  MessageRowTable get messages => session.messages;

  /// Typed access to attachments.
  AttachmentRowTable get attachments => session.attachments;

  /// Typed access to meetings.
  MeetingRowTable get meetings => session.meetings;

  /// Typed access to meeting_attendees.
  MeetingAttendeeRowTable get meetingAttendees => session.meetingAttendees;

  /// Commits successful work and rolls back callback or SQL failures.
  ///
  /// A caught SQL failure still rolls back. The callback scope expires on return.
  Future<T> transaction<T>(
    Future<T> Function(AppSession session) action, {
    Isolation isolation = Isolation.serializable,
    bool readOnly = false,
  }) => _database.transaction(
    (session) => action(AppSession._(session)),
    isolation: isolation,
    readOnly: readOnly,
  );

  /// Waits for active work and releases the owned driver.
  Future<void> close() => _database.close();
}

/// Generated tables share one explicit raw execution scope.
final class AppSession implements Session {
  AppSession._(this._session);
  final Session _session;

  /// Typed access to admins in this scope.
  late final AdminRowTable admins = AdminRowTable._(
    TableQuery<models.AdminRow>(_session, _adminsDefinition, _decodeAdminRow),
  );

  /// Typed access to users in this scope.
  late final UserRowTable users = UserRowTable._(
    TableQuery<models.UserRow>(_session, _usersDefinition, _decodeUserRow),
  );

  /// Typed access to refresh_tokens in this scope.
  late final RefreshTokenRowTable refreshTokens = RefreshTokenRowTable._(
    TableQuery<models.RefreshTokenRow>(
      _session,
      _refreshTokensDefinition,
      _decodeRefreshTokenRow,
    ),
  );

  /// Typed access to sessions in this scope.
  late final SessionRowTable sessions = SessionRowTable._(
    TableQuery<models.SessionRow>(
      _session,
      _sessionsDefinition,
      _decodeSessionRow,
    ),
  );

  /// Typed access to departments in this scope.
  late final DepartmentRowTable departments = DepartmentRowTable._(
    TableQuery<models.DepartmentRow>(
      _session,
      _departmentsDefinition,
      _decodeDepartmentRow,
    ),
  );

  /// Typed access to projects in this scope.
  late final ProjectRowTable projects = ProjectRowTable._(
    TableQuery<models.ProjectRow>(
      _session,
      _projectsDefinition,
      _decodeProjectRow,
    ),
  );

  /// Typed access to tasks in this scope.
  late final TaskRowTable tasks = TaskRowTable._(
    TableQuery<models.TaskRow>(_session, _tasksDefinition, _decodeTaskRow),
  );

  /// Typed access to messages in this scope.
  late final MessageRowTable messages = MessageRowTable._(
    TableQuery<models.MessageRow>(
      _session,
      _messagesDefinition,
      _decodeMessageRow,
    ),
  );

  /// Typed access to attachments in this scope.
  late final AttachmentRowTable attachments = AttachmentRowTable._(
    TableQuery<models.AttachmentRow>(
      _session,
      _attachmentsDefinition,
      _decodeAttachmentRow,
    ),
  );

  /// Typed access to meetings in this scope.
  late final MeetingRowTable meetings = MeetingRowTable._(
    TableQuery<models.MeetingRow>(
      _session,
      _meetingsDefinition,
      _decodeMeetingRow,
    ),
  );

  /// Typed access to meeting_attendees in this scope.
  late final MeetingAttendeeRowTable meetingAttendees =
      MeetingAttendeeRowTable._(
        TableQuery<models.MeetingAttendeeRow>(
          _session,
          _meetingAttendeesDefinition,
          _decodeMeetingAttendeeRow,
        ),
      );
  @override
  Engine get engine => _session.engine;
  @override
  String get schema => _session.schema;
  @override
  Capabilities get capabilities => _session.capabilities;
  @override
  bool get inTransaction => _session.inTransaction;
  @override
  Future<QueryResult> run(String sql, {List<Object?> parameters = const []}) =>
      _session.run(sql, parameters: parameters);
}

const _adminsDefinition = TableDefinition("admins", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "name",
    field: "name",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "email",
    field: "email",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: true,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "password_hash",
    field: "passwordHash",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "avatar",
    field: "avatar",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.AdminRow _decodeAdminRow(List<Object?> row) => models.AdminRow(
  id: decodeValue<int>(row[0]),
  name: decodeValue<String>(row[1]),
  email: decodeValue<String>(row[2]),
  createdAt: decodeValue<DateTime>(row[3]),
  updatedAt: row[4] == null ? null : decodeValue<DateTime>(row[4]),
  passwordHash: decodeValue<String>(row[5]),
  avatar: row[6] == null ? null : decodeValue<String>(row[6]),
);

/// An immutable query over the admins table.
final class AdminRowTable {
  AdminRowTable._(this._query);
  final TableQuery<models.AdminRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  AdminRowCreate get create => _AdminRowCreate(_query);

  /// Creates one row, or returns null on a conflict with the selected unique field.
  ///
  /// The conflict value must be supplied and non-null. Other constraint errors
  /// propagate. Query filters, ordering and pagination are rejected.
  AdminRowCreateIfAbsent get createIfAbsent => _AdminRowCreateIfAbsent(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  AdminRowUpdate get update => _AdminRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.AdminRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.AdminRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.AdminRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  AdminRowTable where({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String>? email,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
    Filter<String>? passwordHash,
    Filter<String?>? avatar,
  }) => AdminRowTable._(
    _query.whereFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "avatar": ?avatar,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  AdminRowTable whereAny({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String>? email,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
    Filter<String>? passwordHash,
    Filter<String?>? avatar,
  }) => AdminRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "avatar": ?avatar,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  AdminRowTable orderBy({
    Direction? id,
    Direction? name,
    Direction? email,
    Direction? createdAt,
    Direction? updatedAt,
    Direction? passwordHash,
    Direction? avatar,
  }) => AdminRowTable._(
    _query.orderByFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "avatar": ?avatar,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  AdminRowTable limit(int count) => AdminRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  AdminRowTable offset(int count) => AdminRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.AdminRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "admins.",
    );
  }
}

/// Typed creation arguments for admins.
abstract interface class AdminRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.AdminRow> call({
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,
    required String passwordHash,
    String? avatar,
  });
}

final class _AdminRowCreate implements AdminRowCreate {
  _AdminRowCreate(this._query);
  final TableQuery<models.AdminRow> _query;
  @override
  Future<models.AdminRow> call({
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? avatar = _absent,
  }) => _query.insert({
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(avatar)) "avatar": avatar,
  });
}

/// Typed partial update arguments for admins.
abstract interface class AdminRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.AdminRow?> call(
    int key, {
    String name,
    String email,
    DateTime createdAt,
    DateTime? updatedAt,
    String passwordHash,
    String? avatar,
  });
}

final class _AdminRowUpdate implements AdminRowUpdate {
  _AdminRowUpdate(this._query);
  final TableQuery<models.AdminRow> _query;
  @override
  Future<models.AdminRow?> call(
    int key, {
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? avatar = _absent,
  }) => _query.updateById(key, {
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(avatar)) "avatar": avatar,
  });
}

/// Single-column unique constraints that can prevent creation of admins.
final class AdminRowUnique {
  const AdminRowUnique._(this._field);
  final String _field;

  /// Conflict target: email.
  static const email = AdminRowUnique._("email");
}

/// Typed creation arguments with an explicit unique conflict target.
abstract interface class AdminRowCreateIfAbsent {
  /// Returns the inserted row, or null for a conflict with the selected target.
  /// The target value must be supplied and non-null; other SQL failures propagate.
  Future<models.AdminRow?> call(
    AdminRowUnique target, {
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,
    required String passwordHash,
    String? avatar,
  });
}

final class _AdminRowCreateIfAbsent implements AdminRowCreateIfAbsent {
  _AdminRowCreateIfAbsent(this._query);
  final TableQuery<models.AdminRow> _query;
  @override
  Future<models.AdminRow?> call(
    AdminRowUnique target, {
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? avatar = _absent,
  }) => _query.insertIfAbsent({
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(avatar)) "avatar": avatar,
  }, conflictField: target._field);
}

const _usersDefinition = TableDefinition("users", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "name",
    field: "name",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "email",
    field: "email",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: true,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "password_hash",
    field: "passwordHash",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "department_id",
    field: "departmentId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("departments", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "is_active",
    field: "isActive",
    type: ScalarType.boolean,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    defaultValue: true,
  ),
  ColumnDefinition(
    name: "last_seen_at",
    field: "lastSeenAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "avatar",
    field: "avatar",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "permissions",
    field: "permissions",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    defaultValue: "inbox",
  ),
]);
models.UserRow _decodeUserRow(List<Object?> row) => models.UserRow(
  id: decodeValue<int>(row[0]),
  name: decodeValue<String>(row[1]),
  email: decodeValue<String>(row[2]),
  createdAt: decodeValue<DateTime>(row[3]),
  updatedAt: row[4] == null ? null : decodeValue<DateTime>(row[4]),
  passwordHash: decodeValue<String>(row[5]),
  adminId: decodeValue<int>(row[6]),
  departmentId: row[7] == null ? null : decodeValue<int>(row[7]),
  isActive: decodeValue<bool>(row[8]),
  lastSeenAt: row[9] == null ? null : decodeValue<DateTime>(row[9]),
  avatar: row[10] == null ? null : decodeValue<String>(row[10]),
  permissions: decodeValue<String>(row[11]),
);

/// An immutable query over the users table.
final class UserRowTable {
  UserRowTable._(this._query);
  final TableQuery<models.UserRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  UserRowCreate get create => _UserRowCreate(_query);

  /// Creates one row, or returns null on a conflict with the selected unique field.
  ///
  /// The conflict value must be supplied and non-null. Other constraint errors
  /// propagate. Query filters, ordering and pagination are rejected.
  UserRowCreateIfAbsent get createIfAbsent => _UserRowCreateIfAbsent(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  UserRowUpdate get update => _UserRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.UserRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.UserRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.UserRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  UserRowTable where({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String>? email,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
    Filter<String>? passwordHash,
    Filter<int>? adminId,
    Filter<int?>? departmentId,
    Filter<bool>? isActive,
    Filter<DateTime?>? lastSeenAt,
    Filter<String?>? avatar,
    Filter<String>? permissions,
  }) => UserRowTable._(
    _query.whereFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "adminId": ?adminId,
      "departmentId": ?departmentId,
      "isActive": ?isActive,
      "lastSeenAt": ?lastSeenAt,
      "avatar": ?avatar,
      "permissions": ?permissions,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  UserRowTable whereAny({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String>? email,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
    Filter<String>? passwordHash,
    Filter<int>? adminId,
    Filter<int?>? departmentId,
    Filter<bool>? isActive,
    Filter<DateTime?>? lastSeenAt,
    Filter<String?>? avatar,
    Filter<String>? permissions,
  }) => UserRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "adminId": ?adminId,
      "departmentId": ?departmentId,
      "isActive": ?isActive,
      "lastSeenAt": ?lastSeenAt,
      "avatar": ?avatar,
      "permissions": ?permissions,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  UserRowTable orderBy({
    Direction? id,
    Direction? name,
    Direction? email,
    Direction? createdAt,
    Direction? updatedAt,
    Direction? passwordHash,
    Direction? adminId,
    Direction? departmentId,
    Direction? isActive,
    Direction? lastSeenAt,
    Direction? avatar,
    Direction? permissions,
  }) => UserRowTable._(
    _query.orderByFields({
      "id": ?id,
      "name": ?name,
      "email": ?email,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
      "passwordHash": ?passwordHash,
      "adminId": ?adminId,
      "departmentId": ?departmentId,
      "isActive": ?isActive,
      "lastSeenAt": ?lastSeenAt,
      "avatar": ?avatar,
      "permissions": ?permissions,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  UserRowTable limit(int count) => UserRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  UserRowTable offset(int count) => UserRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.UserRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "users.",
    );
  }
}

/// Typed creation arguments for users.
abstract interface class UserRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.UserRow> call({
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    bool isActive,
    DateTime? lastSeenAt,
    String? avatar,
    String permissions,
  });
}

final class _UserRowCreate implements UserRowCreate {
  _UserRowCreate(this._query);
  final TableQuery<models.UserRow> _query;
  @override
  Future<models.UserRow> call({
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? adminId = _absent,
    Object? departmentId = _absent,
    Object? isActive = _absent,
    Object? lastSeenAt = _absent,
    Object? avatar = _absent,
    Object? permissions = _absent,
  }) => _query.insert({
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(departmentId)) "departmentId": departmentId,
    if (_provided(isActive)) "isActive": isActive,
    if (_provided(lastSeenAt)) "lastSeenAt": lastSeenAt,
    if (_provided(avatar)) "avatar": avatar,
    if (_provided(permissions)) "permissions": permissions,
  });
}

/// Typed partial update arguments for users.
abstract interface class UserRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.UserRow?> call(
    int key, {
    String name,
    String email,
    DateTime createdAt,
    DateTime? updatedAt,
    String passwordHash,
    int adminId,
    int? departmentId,
    bool isActive,
    DateTime? lastSeenAt,
    String? avatar,
    String permissions,
  });
}

final class _UserRowUpdate implements UserRowUpdate {
  _UserRowUpdate(this._query);
  final TableQuery<models.UserRow> _query;
  @override
  Future<models.UserRow?> call(
    int key, {
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? adminId = _absent,
    Object? departmentId = _absent,
    Object? isActive = _absent,
    Object? lastSeenAt = _absent,
    Object? avatar = _absent,
    Object? permissions = _absent,
  }) => _query.updateById(key, {
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(departmentId)) "departmentId": departmentId,
    if (_provided(isActive)) "isActive": isActive,
    if (_provided(lastSeenAt)) "lastSeenAt": lastSeenAt,
    if (_provided(avatar)) "avatar": avatar,
    if (_provided(permissions)) "permissions": permissions,
  });
}

/// Single-column unique constraints that can prevent creation of users.
final class UserRowUnique {
  const UserRowUnique._(this._field);
  final String _field;

  /// Conflict target: email.
  static const email = UserRowUnique._("email");
}

/// Typed creation arguments with an explicit unique conflict target.
abstract interface class UserRowCreateIfAbsent {
  /// Returns the inserted row, or null for a conflict with the selected target.
  /// The target value must be supplied and non-null; other SQL failures propagate.
  Future<models.UserRow?> call(
    UserRowUnique target, {
    required String name,
    required String email,
    required DateTime createdAt,
    DateTime? updatedAt,
    required String passwordHash,
    required int adminId,
    int? departmentId,
    bool isActive,
    DateTime? lastSeenAt,
    String? avatar,
    String permissions,
  });
}

final class _UserRowCreateIfAbsent implements UserRowCreateIfAbsent {
  _UserRowCreateIfAbsent(this._query);
  final TableQuery<models.UserRow> _query;
  @override
  Future<models.UserRow?> call(
    UserRowUnique target, {
    Object? name = _absent,
    Object? email = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
    Object? passwordHash = _absent,
    Object? adminId = _absent,
    Object? departmentId = _absent,
    Object? isActive = _absent,
    Object? lastSeenAt = _absent,
    Object? avatar = _absent,
    Object? permissions = _absent,
  }) => _query.insertIfAbsent({
    if (_provided(name)) "name": name,
    if (_provided(email)) "email": email,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
    if (_provided(passwordHash)) "passwordHash": passwordHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(departmentId)) "departmentId": departmentId,
    if (_provided(isActive)) "isActive": isActive,
    if (_provided(lastSeenAt)) "lastSeenAt": lastSeenAt,
    if (_provided(avatar)) "avatar": avatar,
    if (_provided(permissions)) "permissions": permissions,
  }, conflictField: target._field);
}

const _refreshTokensDefinition = TableDefinition("refresh_tokens", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "token_hash",
    field: "tokenHash",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: true,
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "user_id",
    field: "userId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "expires_at",
    field: "expiresAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "revoked_at",
    field: "revokedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "session_id",
    field: "sessionId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("sessions", "id", onDelete: "cascade"),
  ),
]);
models.RefreshTokenRow _decodeRefreshTokenRow(List<Object?> row) =>
    models.RefreshTokenRow(
      id: decodeValue<int>(row[0]),
      tokenHash: decodeValue<String>(row[1]),
      adminId: row[2] == null ? null : decodeValue<int>(row[2]),
      userId: row[3] == null ? null : decodeValue<int>(row[3]),
      expiresAt: decodeValue<DateTime>(row[4]),
      createdAt: decodeValue<DateTime>(row[5]),
      revokedAt: row[6] == null ? null : decodeValue<DateTime>(row[6]),
      sessionId: decodeValue<int>(row[7]),
    );

/// An immutable query over the refresh_tokens table.
final class RefreshTokenRowTable {
  RefreshTokenRowTable._(this._query);
  final TableQuery<models.RefreshTokenRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  RefreshTokenRowCreate get create => _RefreshTokenRowCreate(_query);

  /// Creates one row, or returns null on a conflict with the selected unique field.
  ///
  /// The conflict value must be supplied and non-null. Other constraint errors
  /// propagate. Query filters, ordering and pagination are rejected.
  RefreshTokenRowCreateIfAbsent get createIfAbsent =>
      _RefreshTokenRowCreateIfAbsent(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  RefreshTokenRowUpdate get update => _RefreshTokenRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.RefreshTokenRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.RefreshTokenRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.RefreshTokenRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  RefreshTokenRowTable where({
    Filter<int>? id,
    Filter<String>? tokenHash,
    Filter<int?>? adminId,
    Filter<int?>? userId,
    Filter<DateTime>? expiresAt,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? revokedAt,
    Filter<int>? sessionId,
  }) => RefreshTokenRowTable._(
    _query.whereFields({
      "id": ?id,
      "tokenHash": ?tokenHash,
      "adminId": ?adminId,
      "userId": ?userId,
      "expiresAt": ?expiresAt,
      "createdAt": ?createdAt,
      "revokedAt": ?revokedAt,
      "sessionId": ?sessionId,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  RefreshTokenRowTable whereAny({
    Filter<int>? id,
    Filter<String>? tokenHash,
    Filter<int?>? adminId,
    Filter<int?>? userId,
    Filter<DateTime>? expiresAt,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? revokedAt,
    Filter<int>? sessionId,
  }) => RefreshTokenRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "tokenHash": ?tokenHash,
      "adminId": ?adminId,
      "userId": ?userId,
      "expiresAt": ?expiresAt,
      "createdAt": ?createdAt,
      "revokedAt": ?revokedAt,
      "sessionId": ?sessionId,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  RefreshTokenRowTable orderBy({
    Direction? id,
    Direction? tokenHash,
    Direction? adminId,
    Direction? userId,
    Direction? expiresAt,
    Direction? createdAt,
    Direction? revokedAt,
    Direction? sessionId,
  }) => RefreshTokenRowTable._(
    _query.orderByFields({
      "id": ?id,
      "tokenHash": ?tokenHash,
      "adminId": ?adminId,
      "userId": ?userId,
      "expiresAt": ?expiresAt,
      "createdAt": ?createdAt,
      "revokedAt": ?revokedAt,
      "sessionId": ?sessionId,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  RefreshTokenRowTable limit(int count) =>
      RefreshTokenRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  RefreshTokenRowTable offset(int count) =>
      RefreshTokenRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.RefreshTokenRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "refresh_tokens.",
    );
  }
}

/// Typed creation arguments for refresh_tokens.
abstract interface class RefreshTokenRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.RefreshTokenRow> call({
    required String tokenHash,
    int? adminId,
    int? userId,
    required DateTime expiresAt,
    required DateTime createdAt,
    DateTime? revokedAt,
    required int sessionId,
  });
}

final class _RefreshTokenRowCreate implements RefreshTokenRowCreate {
  _RefreshTokenRowCreate(this._query);
  final TableQuery<models.RefreshTokenRow> _query;
  @override
  Future<models.RefreshTokenRow> call({
    Object? tokenHash = _absent,
    Object? adminId = _absent,
    Object? userId = _absent,
    Object? expiresAt = _absent,
    Object? createdAt = _absent,
    Object? revokedAt = _absent,
    Object? sessionId = _absent,
  }) => _query.insert({
    if (_provided(tokenHash)) "tokenHash": tokenHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(userId)) "userId": userId,
    if (_provided(expiresAt)) "expiresAt": expiresAt,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(revokedAt)) "revokedAt": revokedAt,
    if (_provided(sessionId)) "sessionId": sessionId,
  });
}

/// Typed partial update arguments for refresh_tokens.
abstract interface class RefreshTokenRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.RefreshTokenRow?> call(
    int key, {
    String tokenHash,
    int? adminId,
    int? userId,
    DateTime expiresAt,
    DateTime createdAt,
    DateTime? revokedAt,
    int sessionId,
  });
}

final class _RefreshTokenRowUpdate implements RefreshTokenRowUpdate {
  _RefreshTokenRowUpdate(this._query);
  final TableQuery<models.RefreshTokenRow> _query;
  @override
  Future<models.RefreshTokenRow?> call(
    int key, {
    Object? tokenHash = _absent,
    Object? adminId = _absent,
    Object? userId = _absent,
    Object? expiresAt = _absent,
    Object? createdAt = _absent,
    Object? revokedAt = _absent,
    Object? sessionId = _absent,
  }) => _query.updateById(key, {
    if (_provided(tokenHash)) "tokenHash": tokenHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(userId)) "userId": userId,
    if (_provided(expiresAt)) "expiresAt": expiresAt,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(revokedAt)) "revokedAt": revokedAt,
    if (_provided(sessionId)) "sessionId": sessionId,
  });
}

/// Single-column unique constraints that can prevent creation of refresh_tokens.
final class RefreshTokenRowUnique {
  const RefreshTokenRowUnique._(this._field);
  final String _field;

  /// Conflict target: tokenHash.
  static const tokenHash = RefreshTokenRowUnique._("tokenHash");
}

/// Typed creation arguments with an explicit unique conflict target.
abstract interface class RefreshTokenRowCreateIfAbsent {
  /// Returns the inserted row, or null for a conflict with the selected target.
  /// The target value must be supplied and non-null; other SQL failures propagate.
  Future<models.RefreshTokenRow?> call(
    RefreshTokenRowUnique target, {
    required String tokenHash,
    int? adminId,
    int? userId,
    required DateTime expiresAt,
    required DateTime createdAt,
    DateTime? revokedAt,
    required int sessionId,
  });
}

final class _RefreshTokenRowCreateIfAbsent
    implements RefreshTokenRowCreateIfAbsent {
  _RefreshTokenRowCreateIfAbsent(this._query);
  final TableQuery<models.RefreshTokenRow> _query;
  @override
  Future<models.RefreshTokenRow?> call(
    RefreshTokenRowUnique target, {
    Object? tokenHash = _absent,
    Object? adminId = _absent,
    Object? userId = _absent,
    Object? expiresAt = _absent,
    Object? createdAt = _absent,
    Object? revokedAt = _absent,
    Object? sessionId = _absent,
  }) => _query.insertIfAbsent({
    if (_provided(tokenHash)) "tokenHash": tokenHash,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(userId)) "userId": userId,
    if (_provided(expiresAt)) "expiresAt": expiresAt,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(revokedAt)) "revokedAt": revokedAt,
    if (_provided(sessionId)) "sessionId": sessionId,
  }, conflictField: target._field);
}

const _sessionsDefinition = TableDefinition("sessions", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "user_id",
    field: "userId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "user_agent",
    field: "userAgent",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "ip_address",
    field: "ipAddress",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "location",
    field: "location",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "last_active_at",
    field: "lastActiveAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "expires_at",
    field: "expiresAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "revoked_at",
    field: "revokedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.SessionRow _decodeSessionRow(List<Object?> row) => models.SessionRow(
  id: decodeValue<int>(row[0]),
  adminId: row[1] == null ? null : decodeValue<int>(row[1]),
  userId: row[2] == null ? null : decodeValue<int>(row[2]),
  userAgent: row[3] == null ? null : decodeValue<String>(row[3]),
  ipAddress: row[4] == null ? null : decodeValue<String>(row[4]),
  location: row[5] == null ? null : decodeValue<String>(row[5]),
  createdAt: decodeValue<DateTime>(row[6]),
  lastActiveAt: decodeValue<DateTime>(row[7]),
  expiresAt: decodeValue<DateTime>(row[8]),
  revokedAt: row[9] == null ? null : decodeValue<DateTime>(row[9]),
);

/// An immutable query over the sessions table.
final class SessionRowTable {
  SessionRowTable._(this._query);
  final TableQuery<models.SessionRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  SessionRowCreate get create => _SessionRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  SessionRowUpdate get update => _SessionRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.SessionRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.SessionRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.SessionRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  SessionRowTable where({
    Filter<int>? id,
    Filter<int?>? adminId,
    Filter<int?>? userId,
    Filter<String?>? userAgent,
    Filter<String?>? ipAddress,
    Filter<String?>? location,
    Filter<DateTime>? createdAt,
    Filter<DateTime>? lastActiveAt,
    Filter<DateTime>? expiresAt,
    Filter<DateTime?>? revokedAt,
  }) => SessionRowTable._(
    _query.whereFields({
      "id": ?id,
      "adminId": ?adminId,
      "userId": ?userId,
      "userAgent": ?userAgent,
      "ipAddress": ?ipAddress,
      "location": ?location,
      "createdAt": ?createdAt,
      "lastActiveAt": ?lastActiveAt,
      "expiresAt": ?expiresAt,
      "revokedAt": ?revokedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  SessionRowTable whereAny({
    Filter<int>? id,
    Filter<int?>? adminId,
    Filter<int?>? userId,
    Filter<String?>? userAgent,
    Filter<String?>? ipAddress,
    Filter<String?>? location,
    Filter<DateTime>? createdAt,
    Filter<DateTime>? lastActiveAt,
    Filter<DateTime>? expiresAt,
    Filter<DateTime?>? revokedAt,
  }) => SessionRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "adminId": ?adminId,
      "userId": ?userId,
      "userAgent": ?userAgent,
      "ipAddress": ?ipAddress,
      "location": ?location,
      "createdAt": ?createdAt,
      "lastActiveAt": ?lastActiveAt,
      "expiresAt": ?expiresAt,
      "revokedAt": ?revokedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  SessionRowTable orderBy({
    Direction? id,
    Direction? adminId,
    Direction? userId,
    Direction? userAgent,
    Direction? ipAddress,
    Direction? location,
    Direction? createdAt,
    Direction? lastActiveAt,
    Direction? expiresAt,
    Direction? revokedAt,
  }) => SessionRowTable._(
    _query.orderByFields({
      "id": ?id,
      "adminId": ?adminId,
      "userId": ?userId,
      "userAgent": ?userAgent,
      "ipAddress": ?ipAddress,
      "location": ?location,
      "createdAt": ?createdAt,
      "lastActiveAt": ?lastActiveAt,
      "expiresAt": ?expiresAt,
      "revokedAt": ?revokedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  SessionRowTable limit(int count) => SessionRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  SessionRowTable offset(int count) => SessionRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.SessionRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "sessions.",
    );
  }
}

/// Typed creation arguments for sessions.
abstract interface class SessionRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.SessionRow> call({
    int? adminId,
    int? userId,
    String? userAgent,
    String? ipAddress,
    String? location,
    required DateTime createdAt,
    required DateTime lastActiveAt,
    required DateTime expiresAt,
    DateTime? revokedAt,
  });
}

final class _SessionRowCreate implements SessionRowCreate {
  _SessionRowCreate(this._query);
  final TableQuery<models.SessionRow> _query;
  @override
  Future<models.SessionRow> call({
    Object? adminId = _absent,
    Object? userId = _absent,
    Object? userAgent = _absent,
    Object? ipAddress = _absent,
    Object? location = _absent,
    Object? createdAt = _absent,
    Object? lastActiveAt = _absent,
    Object? expiresAt = _absent,
    Object? revokedAt = _absent,
  }) => _query.insert({
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(userId)) "userId": userId,
    if (_provided(userAgent)) "userAgent": userAgent,
    if (_provided(ipAddress)) "ipAddress": ipAddress,
    if (_provided(location)) "location": location,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(lastActiveAt)) "lastActiveAt": lastActiveAt,
    if (_provided(expiresAt)) "expiresAt": expiresAt,
    if (_provided(revokedAt)) "revokedAt": revokedAt,
  });
}

/// Typed partial update arguments for sessions.
abstract interface class SessionRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.SessionRow?> call(
    int key, {
    int? adminId,
    int? userId,
    String? userAgent,
    String? ipAddress,
    String? location,
    DateTime createdAt,
    DateTime lastActiveAt,
    DateTime expiresAt,
    DateTime? revokedAt,
  });
}

final class _SessionRowUpdate implements SessionRowUpdate {
  _SessionRowUpdate(this._query);
  final TableQuery<models.SessionRow> _query;
  @override
  Future<models.SessionRow?> call(
    int key, {
    Object? adminId = _absent,
    Object? userId = _absent,
    Object? userAgent = _absent,
    Object? ipAddress = _absent,
    Object? location = _absent,
    Object? createdAt = _absent,
    Object? lastActiveAt = _absent,
    Object? expiresAt = _absent,
    Object? revokedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(userId)) "userId": userId,
    if (_provided(userAgent)) "userAgent": userAgent,
    if (_provided(ipAddress)) "ipAddress": ipAddress,
    if (_provided(location)) "location": location,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(lastActiveAt)) "lastActiveAt": lastActiveAt,
    if (_provided(expiresAt)) "expiresAt": expiresAt,
    if (_provided(revokedAt)) "revokedAt": revokedAt,
  });
}

const _departmentsDefinition = TableDefinition("departments", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "name",
    field: "name",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "description",
    field: "description",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.DepartmentRow _decodeDepartmentRow(List<Object?> row) =>
    models.DepartmentRow(
      id: decodeValue<int>(row[0]),
      name: decodeValue<String>(row[1]),
      description: row[2] == null ? null : decodeValue<String>(row[2]),
      adminId: decodeValue<int>(row[3]),
      createdAt: decodeValue<DateTime>(row[4]),
      updatedAt: row[5] == null ? null : decodeValue<DateTime>(row[5]),
    );

/// An immutable query over the departments table.
final class DepartmentRowTable {
  DepartmentRowTable._(this._query);
  final TableQuery<models.DepartmentRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  DepartmentRowCreate get create => _DepartmentRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  DepartmentRowUpdate get update => _DepartmentRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.DepartmentRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.DepartmentRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.DepartmentRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  DepartmentRowTable where({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String?>? description,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => DepartmentRowTable._(
    _query.whereFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  DepartmentRowTable whereAny({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String?>? description,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => DepartmentRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  DepartmentRowTable orderBy({
    Direction? id,
    Direction? name,
    Direction? description,
    Direction? adminId,
    Direction? createdAt,
    Direction? updatedAt,
  }) => DepartmentRowTable._(
    _query.orderByFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  DepartmentRowTable limit(int count) =>
      DepartmentRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  DepartmentRowTable offset(int count) =>
      DepartmentRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.DepartmentRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "departments.",
    );
  }
}

/// Typed creation arguments for departments.
abstract interface class DepartmentRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.DepartmentRow> call({
    required String name,
    String? description,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _DepartmentRowCreate implements DepartmentRowCreate {
  _DepartmentRowCreate(this._query);
  final TableQuery<models.DepartmentRow> _query;
  @override
  Future<models.DepartmentRow> call({
    Object? name = _absent,
    Object? description = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.insert({
    if (_provided(name)) "name": name,
    if (_provided(description)) "description": description,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

/// Typed partial update arguments for departments.
abstract interface class DepartmentRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.DepartmentRow?> call(
    int key, {
    String name,
    String? description,
    int adminId,
    DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _DepartmentRowUpdate implements DepartmentRowUpdate {
  _DepartmentRowUpdate(this._query);
  final TableQuery<models.DepartmentRow> _query;
  @override
  Future<models.DepartmentRow?> call(
    int key, {
    Object? name = _absent,
    Object? description = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(name)) "name": name,
    if (_provided(description)) "description": description,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

const _projectsDefinition = TableDefinition("projects", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "name",
    field: "name",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "description",
    field: "description",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "status",
    field: "status",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "priority",
    field: "priority",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "start_date",
    field: "startDate",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "due_date",
    field: "dueDate",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "department_id",
    field: "departmentId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("departments", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "lead_id",
    field: "leadId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.ProjectRow _decodeProjectRow(List<Object?> row) => models.ProjectRow(
  id: decodeValue<int>(row[0]),
  name: decodeValue<String>(row[1]),
  description: row[2] == null ? null : decodeValue<String>(row[2]),
  status: decodeValue<String>(row[3]),
  priority: decodeValue<String>(row[4]),
  startDate: row[5] == null ? null : decodeValue<DateTime>(row[5]),
  dueDate: row[6] == null ? null : decodeValue<DateTime>(row[6]),
  departmentId: row[7] == null ? null : decodeValue<int>(row[7]),
  leadId: row[8] == null ? null : decodeValue<int>(row[8]),
  adminId: decodeValue<int>(row[9]),
  createdAt: decodeValue<DateTime>(row[10]),
  updatedAt: row[11] == null ? null : decodeValue<DateTime>(row[11]),
);

/// An immutable query over the projects table.
final class ProjectRowTable {
  ProjectRowTable._(this._query);
  final TableQuery<models.ProjectRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  ProjectRowCreate get create => _ProjectRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  ProjectRowUpdate get update => _ProjectRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.ProjectRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.ProjectRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.ProjectRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  ProjectRowTable where({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String?>? description,
    Filter<String>? status,
    Filter<String>? priority,
    Filter<DateTime?>? startDate,
    Filter<DateTime?>? dueDate,
    Filter<int?>? departmentId,
    Filter<int?>? leadId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => ProjectRowTable._(
    _query.whereFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "startDate": ?startDate,
      "dueDate": ?dueDate,
      "departmentId": ?departmentId,
      "leadId": ?leadId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  ProjectRowTable whereAny({
    Filter<int>? id,
    Filter<String>? name,
    Filter<String?>? description,
    Filter<String>? status,
    Filter<String>? priority,
    Filter<DateTime?>? startDate,
    Filter<DateTime?>? dueDate,
    Filter<int?>? departmentId,
    Filter<int?>? leadId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => ProjectRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "startDate": ?startDate,
      "dueDate": ?dueDate,
      "departmentId": ?departmentId,
      "leadId": ?leadId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  ProjectRowTable orderBy({
    Direction? id,
    Direction? name,
    Direction? description,
    Direction? status,
    Direction? priority,
    Direction? startDate,
    Direction? dueDate,
    Direction? departmentId,
    Direction? leadId,
    Direction? adminId,
    Direction? createdAt,
    Direction? updatedAt,
  }) => ProjectRowTable._(
    _query.orderByFields({
      "id": ?id,
      "name": ?name,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "startDate": ?startDate,
      "dueDate": ?dueDate,
      "departmentId": ?departmentId,
      "leadId": ?leadId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  ProjectRowTable limit(int count) => ProjectRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  ProjectRowTable offset(int count) => ProjectRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.ProjectRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "projects.",
    );
  }
}

/// Typed creation arguments for projects.
abstract interface class ProjectRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.ProjectRow> call({
    required String name,
    String? description,
    required String status,
    required String priority,
    DateTime? startDate,
    DateTime? dueDate,
    int? departmentId,
    int? leadId,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _ProjectRowCreate implements ProjectRowCreate {
  _ProjectRowCreate(this._query);
  final TableQuery<models.ProjectRow> _query;
  @override
  Future<models.ProjectRow> call({
    Object? name = _absent,
    Object? description = _absent,
    Object? status = _absent,
    Object? priority = _absent,
    Object? startDate = _absent,
    Object? dueDate = _absent,
    Object? departmentId = _absent,
    Object? leadId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.insert({
    if (_provided(name)) "name": name,
    if (_provided(description)) "description": description,
    if (_provided(status)) "status": status,
    if (_provided(priority)) "priority": priority,
    if (_provided(startDate)) "startDate": startDate,
    if (_provided(dueDate)) "dueDate": dueDate,
    if (_provided(departmentId)) "departmentId": departmentId,
    if (_provided(leadId)) "leadId": leadId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

/// Typed partial update arguments for projects.
abstract interface class ProjectRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.ProjectRow?> call(
    int key, {
    String name,
    String? description,
    String status,
    String priority,
    DateTime? startDate,
    DateTime? dueDate,
    int? departmentId,
    int? leadId,
    int adminId,
    DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _ProjectRowUpdate implements ProjectRowUpdate {
  _ProjectRowUpdate(this._query);
  final TableQuery<models.ProjectRow> _query;
  @override
  Future<models.ProjectRow?> call(
    int key, {
    Object? name = _absent,
    Object? description = _absent,
    Object? status = _absent,
    Object? priority = _absent,
    Object? startDate = _absent,
    Object? dueDate = _absent,
    Object? departmentId = _absent,
    Object? leadId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(name)) "name": name,
    if (_provided(description)) "description": description,
    if (_provided(status)) "status": status,
    if (_provided(priority)) "priority": priority,
    if (_provided(startDate)) "startDate": startDate,
    if (_provided(dueDate)) "dueDate": dueDate,
    if (_provided(departmentId)) "departmentId": departmentId,
    if (_provided(leadId)) "leadId": leadId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

const _tasksDefinition = TableDefinition("tasks", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "title",
    field: "title",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "description",
    field: "description",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "status",
    field: "status",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "priority",
    field: "priority",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "due_date",
    field: "dueDate",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "project_id",
    field: "projectId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("projects", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "assignee_id",
    field: "assigneeId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.TaskRow _decodeTaskRow(List<Object?> row) => models.TaskRow(
  id: decodeValue<int>(row[0]),
  title: decodeValue<String>(row[1]),
  description: row[2] == null ? null : decodeValue<String>(row[2]),
  status: decodeValue<String>(row[3]),
  priority: decodeValue<String>(row[4]),
  dueDate: row[5] == null ? null : decodeValue<DateTime>(row[5]),
  projectId: row[6] == null ? null : decodeValue<int>(row[6]),
  assigneeId: row[7] == null ? null : decodeValue<int>(row[7]),
  adminId: decodeValue<int>(row[8]),
  createdAt: decodeValue<DateTime>(row[9]),
  updatedAt: row[10] == null ? null : decodeValue<DateTime>(row[10]),
);

/// An immutable query over the tasks table.
final class TaskRowTable {
  TaskRowTable._(this._query);
  final TableQuery<models.TaskRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  TaskRowCreate get create => _TaskRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  TaskRowUpdate get update => _TaskRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.TaskRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.TaskRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.TaskRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  TaskRowTable where({
    Filter<int>? id,
    Filter<String>? title,
    Filter<String?>? description,
    Filter<String>? status,
    Filter<String>? priority,
    Filter<DateTime?>? dueDate,
    Filter<int?>? projectId,
    Filter<int?>? assigneeId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => TaskRowTable._(
    _query.whereFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "dueDate": ?dueDate,
      "projectId": ?projectId,
      "assigneeId": ?assigneeId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  TaskRowTable whereAny({
    Filter<int>? id,
    Filter<String>? title,
    Filter<String?>? description,
    Filter<String>? status,
    Filter<String>? priority,
    Filter<DateTime?>? dueDate,
    Filter<int?>? projectId,
    Filter<int?>? assigneeId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => TaskRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "dueDate": ?dueDate,
      "projectId": ?projectId,
      "assigneeId": ?assigneeId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  TaskRowTable orderBy({
    Direction? id,
    Direction? title,
    Direction? description,
    Direction? status,
    Direction? priority,
    Direction? dueDate,
    Direction? projectId,
    Direction? assigneeId,
    Direction? adminId,
    Direction? createdAt,
    Direction? updatedAt,
  }) => TaskRowTable._(
    _query.orderByFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "status": ?status,
      "priority": ?priority,
      "dueDate": ?dueDate,
      "projectId": ?projectId,
      "assigneeId": ?assigneeId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  TaskRowTable limit(int count) => TaskRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  TaskRowTable offset(int count) => TaskRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.TaskRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "tasks.",
    );
  }
}

/// Typed creation arguments for tasks.
abstract interface class TaskRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.TaskRow> call({
    required String title,
    String? description,
    required String status,
    required String priority,
    DateTime? dueDate,
    int? projectId,
    int? assigneeId,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _TaskRowCreate implements TaskRowCreate {
  _TaskRowCreate(this._query);
  final TableQuery<models.TaskRow> _query;
  @override
  Future<models.TaskRow> call({
    Object? title = _absent,
    Object? description = _absent,
    Object? status = _absent,
    Object? priority = _absent,
    Object? dueDate = _absent,
    Object? projectId = _absent,
    Object? assigneeId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.insert({
    if (_provided(title)) "title": title,
    if (_provided(description)) "description": description,
    if (_provided(status)) "status": status,
    if (_provided(priority)) "priority": priority,
    if (_provided(dueDate)) "dueDate": dueDate,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(assigneeId)) "assigneeId": assigneeId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

/// Typed partial update arguments for tasks.
abstract interface class TaskRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.TaskRow?> call(
    int key, {
    String title,
    String? description,
    String status,
    String priority,
    DateTime? dueDate,
    int? projectId,
    int? assigneeId,
    int adminId,
    DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _TaskRowUpdate implements TaskRowUpdate {
  _TaskRowUpdate(this._query);
  final TableQuery<models.TaskRow> _query;
  @override
  Future<models.TaskRow?> call(
    int key, {
    Object? title = _absent,
    Object? description = _absent,
    Object? status = _absent,
    Object? priority = _absent,
    Object? dueDate = _absent,
    Object? projectId = _absent,
    Object? assigneeId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(title)) "title": title,
    if (_provided(description)) "description": description,
    if (_provided(status)) "status": status,
    if (_provided(priority)) "priority": priority,
    if (_provided(dueDate)) "dueDate": dueDate,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(assigneeId)) "assigneeId": assigneeId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

const _messagesDefinition = TableDefinition("messages", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "org_admin_id",
    field: "orgAdminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "conversation_key",
    field: "conversationKey",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "sender_admin_id",
    field: "senderAdminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "sender_user_id",
    field: "senderUserId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "recipient_admin_id",
    field: "recipientAdminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "recipient_user_id",
    field: "recipientUserId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "body",
    field: "body",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "read_at",
    field: "readAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "deleted_at",
    field: "deletedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.MessageRow _decodeMessageRow(List<Object?> row) => models.MessageRow(
  id: decodeValue<int>(row[0]),
  orgAdminId: decodeValue<int>(row[1]),
  conversationKey: decodeValue<String>(row[2]),
  senderAdminId: row[3] == null ? null : decodeValue<int>(row[3]),
  senderUserId: row[4] == null ? null : decodeValue<int>(row[4]),
  recipientAdminId: row[5] == null ? null : decodeValue<int>(row[5]),
  recipientUserId: row[6] == null ? null : decodeValue<int>(row[6]),
  body: decodeValue<String>(row[7]),
  createdAt: decodeValue<DateTime>(row[8]),
  readAt: row[9] == null ? null : decodeValue<DateTime>(row[9]),
  deletedAt: row[10] == null ? null : decodeValue<DateTime>(row[10]),
);

/// An immutable query over the messages table.
final class MessageRowTable {
  MessageRowTable._(this._query);
  final TableQuery<models.MessageRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  MessageRowCreate get create => _MessageRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  MessageRowUpdate get update => _MessageRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.MessageRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.MessageRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.MessageRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  MessageRowTable where({
    Filter<int>? id,
    Filter<int>? orgAdminId,
    Filter<String>? conversationKey,
    Filter<int?>? senderAdminId,
    Filter<int?>? senderUserId,
    Filter<int?>? recipientAdminId,
    Filter<int?>? recipientUserId,
    Filter<String>? body,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? readAt,
    Filter<DateTime?>? deletedAt,
  }) => MessageRowTable._(
    _query.whereFields({
      "id": ?id,
      "orgAdminId": ?orgAdminId,
      "conversationKey": ?conversationKey,
      "senderAdminId": ?senderAdminId,
      "senderUserId": ?senderUserId,
      "recipientAdminId": ?recipientAdminId,
      "recipientUserId": ?recipientUserId,
      "body": ?body,
      "createdAt": ?createdAt,
      "readAt": ?readAt,
      "deletedAt": ?deletedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  MessageRowTable whereAny({
    Filter<int>? id,
    Filter<int>? orgAdminId,
    Filter<String>? conversationKey,
    Filter<int?>? senderAdminId,
    Filter<int?>? senderUserId,
    Filter<int?>? recipientAdminId,
    Filter<int?>? recipientUserId,
    Filter<String>? body,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? readAt,
    Filter<DateTime?>? deletedAt,
  }) => MessageRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "orgAdminId": ?orgAdminId,
      "conversationKey": ?conversationKey,
      "senderAdminId": ?senderAdminId,
      "senderUserId": ?senderUserId,
      "recipientAdminId": ?recipientAdminId,
      "recipientUserId": ?recipientUserId,
      "body": ?body,
      "createdAt": ?createdAt,
      "readAt": ?readAt,
      "deletedAt": ?deletedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  MessageRowTable orderBy({
    Direction? id,
    Direction? orgAdminId,
    Direction? conversationKey,
    Direction? senderAdminId,
    Direction? senderUserId,
    Direction? recipientAdminId,
    Direction? recipientUserId,
    Direction? body,
    Direction? createdAt,
    Direction? readAt,
    Direction? deletedAt,
  }) => MessageRowTable._(
    _query.orderByFields({
      "id": ?id,
      "orgAdminId": ?orgAdminId,
      "conversationKey": ?conversationKey,
      "senderAdminId": ?senderAdminId,
      "senderUserId": ?senderUserId,
      "recipientAdminId": ?recipientAdminId,
      "recipientUserId": ?recipientUserId,
      "body": ?body,
      "createdAt": ?createdAt,
      "readAt": ?readAt,
      "deletedAt": ?deletedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  MessageRowTable limit(int count) => MessageRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  MessageRowTable offset(int count) => MessageRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.MessageRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "messages.",
    );
  }
}

/// Typed creation arguments for messages.
abstract interface class MessageRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.MessageRow> call({
    required int orgAdminId,
    required String conversationKey,
    int? senderAdminId,
    int? senderUserId,
    int? recipientAdminId,
    int? recipientUserId,
    required String body,
    required DateTime createdAt,
    DateTime? readAt,
    DateTime? deletedAt,
  });
}

final class _MessageRowCreate implements MessageRowCreate {
  _MessageRowCreate(this._query);
  final TableQuery<models.MessageRow> _query;
  @override
  Future<models.MessageRow> call({
    Object? orgAdminId = _absent,
    Object? conversationKey = _absent,
    Object? senderAdminId = _absent,
    Object? senderUserId = _absent,
    Object? recipientAdminId = _absent,
    Object? recipientUserId = _absent,
    Object? body = _absent,
    Object? createdAt = _absent,
    Object? readAt = _absent,
    Object? deletedAt = _absent,
  }) => _query.insert({
    if (_provided(orgAdminId)) "orgAdminId": orgAdminId,
    if (_provided(conversationKey)) "conversationKey": conversationKey,
    if (_provided(senderAdminId)) "senderAdminId": senderAdminId,
    if (_provided(senderUserId)) "senderUserId": senderUserId,
    if (_provided(recipientAdminId)) "recipientAdminId": recipientAdminId,
    if (_provided(recipientUserId)) "recipientUserId": recipientUserId,
    if (_provided(body)) "body": body,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(readAt)) "readAt": readAt,
    if (_provided(deletedAt)) "deletedAt": deletedAt,
  });
}

/// Typed partial update arguments for messages.
abstract interface class MessageRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.MessageRow?> call(
    int key, {
    int orgAdminId,
    String conversationKey,
    int? senderAdminId,
    int? senderUserId,
    int? recipientAdminId,
    int? recipientUserId,
    String body,
    DateTime createdAt,
    DateTime? readAt,
    DateTime? deletedAt,
  });
}

final class _MessageRowUpdate implements MessageRowUpdate {
  _MessageRowUpdate(this._query);
  final TableQuery<models.MessageRow> _query;
  @override
  Future<models.MessageRow?> call(
    int key, {
    Object? orgAdminId = _absent,
    Object? conversationKey = _absent,
    Object? senderAdminId = _absent,
    Object? senderUserId = _absent,
    Object? recipientAdminId = _absent,
    Object? recipientUserId = _absent,
    Object? body = _absent,
    Object? createdAt = _absent,
    Object? readAt = _absent,
    Object? deletedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(orgAdminId)) "orgAdminId": orgAdminId,
    if (_provided(conversationKey)) "conversationKey": conversationKey,
    if (_provided(senderAdminId)) "senderAdminId": senderAdminId,
    if (_provided(senderUserId)) "senderUserId": senderUserId,
    if (_provided(recipientAdminId)) "recipientAdminId": recipientAdminId,
    if (_provided(recipientUserId)) "recipientUserId": recipientUserId,
    if (_provided(body)) "body": body,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(readAt)) "readAt": readAt,
    if (_provided(deletedAt)) "deletedAt": deletedAt,
  });
}

const _attachmentsDefinition = TableDefinition("attachments", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "uploader_admin_id",
    field: "uploaderAdminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "uploader_user_id",
    field: "uploaderUserId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "project_id",
    field: "projectId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("projects", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "task_id",
    field: "taskId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("tasks", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "message_id",
    field: "messageId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("messages", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "kind",
    field: "kind",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "file_name",
    field: "fileName",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "content_type",
    field: "contentType",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "size",
    field: "size",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "duration_ms",
    field: "durationMs",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "storage_key",
    field: "storageKey",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: true,
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.AttachmentRow _decodeAttachmentRow(List<Object?> row) =>
    models.AttachmentRow(
      id: decodeValue<int>(row[0]),
      adminId: decodeValue<int>(row[1]),
      uploaderAdminId: row[2] == null ? null : decodeValue<int>(row[2]),
      uploaderUserId: row[3] == null ? null : decodeValue<int>(row[3]),
      projectId: row[4] == null ? null : decodeValue<int>(row[4]),
      taskId: row[5] == null ? null : decodeValue<int>(row[5]),
      messageId: row[6] == null ? null : decodeValue<int>(row[6]),
      kind: decodeValue<String>(row[7]),
      fileName: decodeValue<String>(row[8]),
      contentType: decodeValue<String>(row[9]),
      size: decodeValue<int>(row[10]),
      durationMs: row[11] == null ? null : decodeValue<int>(row[11]),
      storageKey: decodeValue<String>(row[12]),
      createdAt: decodeValue<DateTime>(row[13]),
    );

/// An immutable query over the attachments table.
final class AttachmentRowTable {
  AttachmentRowTable._(this._query);
  final TableQuery<models.AttachmentRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  AttachmentRowCreate get create => _AttachmentRowCreate(_query);

  /// Creates one row, or returns null on a conflict with the selected unique field.
  ///
  /// The conflict value must be supplied and non-null. Other constraint errors
  /// propagate. Query filters, ordering and pagination are rejected.
  AttachmentRowCreateIfAbsent get createIfAbsent =>
      _AttachmentRowCreateIfAbsent(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  AttachmentRowUpdate get update => _AttachmentRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.AttachmentRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.AttachmentRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.AttachmentRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  AttachmentRowTable where({
    Filter<int>? id,
    Filter<int>? adminId,
    Filter<int?>? uploaderAdminId,
    Filter<int?>? uploaderUserId,
    Filter<int?>? projectId,
    Filter<int?>? taskId,
    Filter<int?>? messageId,
    Filter<String>? kind,
    Filter<String>? fileName,
    Filter<String>? contentType,
    Filter<int>? size,
    Filter<int?>? durationMs,
    Filter<String>? storageKey,
    Filter<DateTime>? createdAt,
  }) => AttachmentRowTable._(
    _query.whereFields({
      "id": ?id,
      "adminId": ?adminId,
      "uploaderAdminId": ?uploaderAdminId,
      "uploaderUserId": ?uploaderUserId,
      "projectId": ?projectId,
      "taskId": ?taskId,
      "messageId": ?messageId,
      "kind": ?kind,
      "fileName": ?fileName,
      "contentType": ?contentType,
      "size": ?size,
      "durationMs": ?durationMs,
      "storageKey": ?storageKey,
      "createdAt": ?createdAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  AttachmentRowTable whereAny({
    Filter<int>? id,
    Filter<int>? adminId,
    Filter<int?>? uploaderAdminId,
    Filter<int?>? uploaderUserId,
    Filter<int?>? projectId,
    Filter<int?>? taskId,
    Filter<int?>? messageId,
    Filter<String>? kind,
    Filter<String>? fileName,
    Filter<String>? contentType,
    Filter<int>? size,
    Filter<int?>? durationMs,
    Filter<String>? storageKey,
    Filter<DateTime>? createdAt,
  }) => AttachmentRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "adminId": ?adminId,
      "uploaderAdminId": ?uploaderAdminId,
      "uploaderUserId": ?uploaderUserId,
      "projectId": ?projectId,
      "taskId": ?taskId,
      "messageId": ?messageId,
      "kind": ?kind,
      "fileName": ?fileName,
      "contentType": ?contentType,
      "size": ?size,
      "durationMs": ?durationMs,
      "storageKey": ?storageKey,
      "createdAt": ?createdAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  AttachmentRowTable orderBy({
    Direction? id,
    Direction? adminId,
    Direction? uploaderAdminId,
    Direction? uploaderUserId,
    Direction? projectId,
    Direction? taskId,
    Direction? messageId,
    Direction? kind,
    Direction? fileName,
    Direction? contentType,
    Direction? size,
    Direction? durationMs,
    Direction? storageKey,
    Direction? createdAt,
  }) => AttachmentRowTable._(
    _query.orderByFields({
      "id": ?id,
      "adminId": ?adminId,
      "uploaderAdminId": ?uploaderAdminId,
      "uploaderUserId": ?uploaderUserId,
      "projectId": ?projectId,
      "taskId": ?taskId,
      "messageId": ?messageId,
      "kind": ?kind,
      "fileName": ?fileName,
      "contentType": ?contentType,
      "size": ?size,
      "durationMs": ?durationMs,
      "storageKey": ?storageKey,
      "createdAt": ?createdAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  AttachmentRowTable limit(int count) =>
      AttachmentRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  AttachmentRowTable offset(int count) =>
      AttachmentRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.AttachmentRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "attachments.",
    );
  }

  /// Atomically increment supplied fields by key, retaining the where scope.
  AttachmentRowIncrement get increment => _AttachmentRowIncrement(_query);

  /// Atomically decrement supplied fields by key, retaining the where scope.
  AttachmentRowDecrement get decrement => _AttachmentRowDecrement(_query);
}

/// Typed creation arguments for attachments.
abstract interface class AttachmentRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.AttachmentRow> call({
    required int adminId,
    int? uploaderAdminId,
    int? uploaderUserId,
    int? projectId,
    int? taskId,
    int? messageId,
    required String kind,
    required String fileName,
    required String contentType,
    required int size,
    int? durationMs,
    required String storageKey,
    required DateTime createdAt,
  });
}

final class _AttachmentRowCreate implements AttachmentRowCreate {
  _AttachmentRowCreate(this._query);
  final TableQuery<models.AttachmentRow> _query;
  @override
  Future<models.AttachmentRow> call({
    Object? adminId = _absent,
    Object? uploaderAdminId = _absent,
    Object? uploaderUserId = _absent,
    Object? projectId = _absent,
    Object? taskId = _absent,
    Object? messageId = _absent,
    Object? kind = _absent,
    Object? fileName = _absent,
    Object? contentType = _absent,
    Object? size = _absent,
    Object? durationMs = _absent,
    Object? storageKey = _absent,
    Object? createdAt = _absent,
  }) => _query.insert({
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(uploaderAdminId)) "uploaderAdminId": uploaderAdminId,
    if (_provided(uploaderUserId)) "uploaderUserId": uploaderUserId,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(taskId)) "taskId": taskId,
    if (_provided(messageId)) "messageId": messageId,
    if (_provided(kind)) "kind": kind,
    if (_provided(fileName)) "fileName": fileName,
    if (_provided(contentType)) "contentType": contentType,
    if (_provided(size)) "size": size,
    if (_provided(durationMs)) "durationMs": durationMs,
    if (_provided(storageKey)) "storageKey": storageKey,
    if (_provided(createdAt)) "createdAt": createdAt,
  });
}

/// Typed partial update arguments for attachments.
abstract interface class AttachmentRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.AttachmentRow?> call(
    int key, {
    int adminId,
    int? uploaderAdminId,
    int? uploaderUserId,
    int? projectId,
    int? taskId,
    int? messageId,
    String kind,
    String fileName,
    String contentType,
    int size,
    int? durationMs,
    String storageKey,
    DateTime createdAt,
  });
}

final class _AttachmentRowUpdate implements AttachmentRowUpdate {
  _AttachmentRowUpdate(this._query);
  final TableQuery<models.AttachmentRow> _query;
  @override
  Future<models.AttachmentRow?> call(
    int key, {
    Object? adminId = _absent,
    Object? uploaderAdminId = _absent,
    Object? uploaderUserId = _absent,
    Object? projectId = _absent,
    Object? taskId = _absent,
    Object? messageId = _absent,
    Object? kind = _absent,
    Object? fileName = _absent,
    Object? contentType = _absent,
    Object? size = _absent,
    Object? durationMs = _absent,
    Object? storageKey = _absent,
    Object? createdAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(uploaderAdminId)) "uploaderAdminId": uploaderAdminId,
    if (_provided(uploaderUserId)) "uploaderUserId": uploaderUserId,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(taskId)) "taskId": taskId,
    if (_provided(messageId)) "messageId": messageId,
    if (_provided(kind)) "kind": kind,
    if (_provided(fileName)) "fileName": fileName,
    if (_provided(contentType)) "contentType": contentType,
    if (_provided(size)) "size": size,
    if (_provided(durationMs)) "durationMs": durationMs,
    if (_provided(storageKey)) "storageKey": storageKey,
    if (_provided(createdAt)) "createdAt": createdAt,
  });
}

/// Single-column unique constraints that can prevent creation of attachments.
final class AttachmentRowUnique {
  const AttachmentRowUnique._(this._field);
  final String _field;

  /// Conflict target: storageKey.
  static const storageKey = AttachmentRowUnique._("storageKey");
}

/// Typed creation arguments with an explicit unique conflict target.
abstract interface class AttachmentRowCreateIfAbsent {
  /// Returns the inserted row, or null for a conflict with the selected target.
  /// The target value must be supplied and non-null; other SQL failures propagate.
  Future<models.AttachmentRow?> call(
    AttachmentRowUnique target, {
    required int adminId,
    int? uploaderAdminId,
    int? uploaderUserId,
    int? projectId,
    int? taskId,
    int? messageId,
    required String kind,
    required String fileName,
    required String contentType,
    required int size,
    int? durationMs,
    required String storageKey,
    required DateTime createdAt,
  });
}

final class _AttachmentRowCreateIfAbsent
    implements AttachmentRowCreateIfAbsent {
  _AttachmentRowCreateIfAbsent(this._query);
  final TableQuery<models.AttachmentRow> _query;
  @override
  Future<models.AttachmentRow?> call(
    AttachmentRowUnique target, {
    Object? adminId = _absent,
    Object? uploaderAdminId = _absent,
    Object? uploaderUserId = _absent,
    Object? projectId = _absent,
    Object? taskId = _absent,
    Object? messageId = _absent,
    Object? kind = _absent,
    Object? fileName = _absent,
    Object? contentType = _absent,
    Object? size = _absent,
    Object? durationMs = _absent,
    Object? storageKey = _absent,
    Object? createdAt = _absent,
  }) => _query.insertIfAbsent({
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(uploaderAdminId)) "uploaderAdminId": uploaderAdminId,
    if (_provided(uploaderUserId)) "uploaderUserId": uploaderUserId,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(taskId)) "taskId": taskId,
    if (_provided(messageId)) "messageId": messageId,
    if (_provided(kind)) "kind": kind,
    if (_provided(fileName)) "fileName": fileName,
    if (_provided(contentType)) "contentType": contentType,
    if (_provided(size)) "size": size,
    if (_provided(durationMs)) "durationMs": durationMs,
    if (_provided(storageKey)) "storageKey": storageKey,
    if (_provided(createdAt)) "createdAt": createdAt,
  }, conflictField: target._field);
}

/// Typed atomic arithmetic arguments for attachments.
abstract interface class AttachmentRowIncrement {
  /// Returns the changed row, or null when the key, filters or integer bounds
  /// do not match. Integer arithmetic stays within signed 64-bit bounds.
  /// SQLite REAL bounds also return null; PostgreSQL REAL overflow is a SQL error.
  Future<models.AttachmentRow?> call(int key, {int size});
}

final class _AttachmentRowIncrement implements AttachmentRowIncrement {
  _AttachmentRowIncrement(this._query);
  final TableQuery<models.AttachmentRow> _query;
  @override
  Future<models.AttachmentRow?> call(int key, {Object? size = _absent}) =>
      _query.incrementById(key, {if (_provided(size)) "size": _number(size)});
}

/// Typed atomic arithmetic arguments for attachments.
abstract interface class AttachmentRowDecrement {
  /// Returns the changed row, or null when the key, filters or integer bounds
  /// do not match. Integer arithmetic stays within signed 64-bit bounds.
  /// SQLite REAL bounds also return null; PostgreSQL REAL overflow is a SQL error.
  Future<models.AttachmentRow?> call(int key, {int size});
}

final class _AttachmentRowDecrement implements AttachmentRowDecrement {
  _AttachmentRowDecrement(this._query);
  final TableQuery<models.AttachmentRow> _query;
  @override
  Future<models.AttachmentRow?> call(int key, {Object? size = _absent}) =>
      _query.decrementById(key, {if (_provided(size)) "size": _number(size)});
}

const _meetingsDefinition = TableDefinition("meetings", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "title",
    field: "title",
    type: ScalarType.text,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "description",
    field: "description",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "location",
    field: "location",
    type: ScalarType.text,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "starts_at",
    field: "startsAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "ends_at",
    field: "endsAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "project_id",
    field: "projectId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("projects", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "organizer_admin_id",
    field: "organizerAdminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "organizer_user_id",
    field: "organizerUserId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "set null"),
  ),
  ColumnDefinition(
    name: "admin_id",
    field: "adminId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "created_at",
    field: "createdAt",
    type: ScalarType.dateTime,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
  ColumnDefinition(
    name: "updated_at",
    field: "updatedAt",
    type: ScalarType.dateTime,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.MeetingRow _decodeMeetingRow(List<Object?> row) => models.MeetingRow(
  id: decodeValue<int>(row[0]),
  title: decodeValue<String>(row[1]),
  description: row[2] == null ? null : decodeValue<String>(row[2]),
  location: row[3] == null ? null : decodeValue<String>(row[3]),
  startsAt: decodeValue<DateTime>(row[4]),
  endsAt: decodeValue<DateTime>(row[5]),
  projectId: row[6] == null ? null : decodeValue<int>(row[6]),
  organizerAdminId: row[7] == null ? null : decodeValue<int>(row[7]),
  organizerUserId: row[8] == null ? null : decodeValue<int>(row[8]),
  adminId: decodeValue<int>(row[9]),
  createdAt: decodeValue<DateTime>(row[10]),
  updatedAt: row[11] == null ? null : decodeValue<DateTime>(row[11]),
);

/// An immutable query over the meetings table.
final class MeetingRowTable {
  MeetingRowTable._(this._query);
  final TableQuery<models.MeetingRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  MeetingRowCreate get create => _MeetingRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  MeetingRowUpdate get update => _MeetingRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.MeetingRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.MeetingRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.MeetingRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  MeetingRowTable where({
    Filter<int>? id,
    Filter<String>? title,
    Filter<String?>? description,
    Filter<String?>? location,
    Filter<DateTime>? startsAt,
    Filter<DateTime>? endsAt,
    Filter<int?>? projectId,
    Filter<int?>? organizerAdminId,
    Filter<int?>? organizerUserId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => MeetingRowTable._(
    _query.whereFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "location": ?location,
      "startsAt": ?startsAt,
      "endsAt": ?endsAt,
      "projectId": ?projectId,
      "organizerAdminId": ?organizerAdminId,
      "organizerUserId": ?organizerUserId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  MeetingRowTable whereAny({
    Filter<int>? id,
    Filter<String>? title,
    Filter<String?>? description,
    Filter<String?>? location,
    Filter<DateTime>? startsAt,
    Filter<DateTime>? endsAt,
    Filter<int?>? projectId,
    Filter<int?>? organizerAdminId,
    Filter<int?>? organizerUserId,
    Filter<int>? adminId,
    Filter<DateTime>? createdAt,
    Filter<DateTime?>? updatedAt,
  }) => MeetingRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "location": ?location,
      "startsAt": ?startsAt,
      "endsAt": ?endsAt,
      "projectId": ?projectId,
      "organizerAdminId": ?organizerAdminId,
      "organizerUserId": ?organizerUserId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  MeetingRowTable orderBy({
    Direction? id,
    Direction? title,
    Direction? description,
    Direction? location,
    Direction? startsAt,
    Direction? endsAt,
    Direction? projectId,
    Direction? organizerAdminId,
    Direction? organizerUserId,
    Direction? adminId,
    Direction? createdAt,
    Direction? updatedAt,
  }) => MeetingRowTable._(
    _query.orderByFields({
      "id": ?id,
      "title": ?title,
      "description": ?description,
      "location": ?location,
      "startsAt": ?startsAt,
      "endsAt": ?endsAt,
      "projectId": ?projectId,
      "organizerAdminId": ?organizerAdminId,
      "organizerUserId": ?organizerUserId,
      "adminId": ?adminId,
      "createdAt": ?createdAt,
      "updatedAt": ?updatedAt,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  MeetingRowTable limit(int count) => MeetingRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  MeetingRowTable offset(int count) => MeetingRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.MeetingRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "meetings.",
    );
  }
}

/// Typed creation arguments for meetings.
abstract interface class MeetingRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.MeetingRow> call({
    required String title,
    String? description,
    String? location,
    required DateTime startsAt,
    required DateTime endsAt,
    int? projectId,
    int? organizerAdminId,
    int? organizerUserId,
    required int adminId,
    required DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _MeetingRowCreate implements MeetingRowCreate {
  _MeetingRowCreate(this._query);
  final TableQuery<models.MeetingRow> _query;
  @override
  Future<models.MeetingRow> call({
    Object? title = _absent,
    Object? description = _absent,
    Object? location = _absent,
    Object? startsAt = _absent,
    Object? endsAt = _absent,
    Object? projectId = _absent,
    Object? organizerAdminId = _absent,
    Object? organizerUserId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.insert({
    if (_provided(title)) "title": title,
    if (_provided(description)) "description": description,
    if (_provided(location)) "location": location,
    if (_provided(startsAt)) "startsAt": startsAt,
    if (_provided(endsAt)) "endsAt": endsAt,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(organizerAdminId)) "organizerAdminId": organizerAdminId,
    if (_provided(organizerUserId)) "organizerUserId": organizerUserId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

/// Typed partial update arguments for meetings.
abstract interface class MeetingRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.MeetingRow?> call(
    int key, {
    String title,
    String? description,
    String? location,
    DateTime startsAt,
    DateTime endsAt,
    int? projectId,
    int? organizerAdminId,
    int? organizerUserId,
    int adminId,
    DateTime createdAt,
    DateTime? updatedAt,
  });
}

final class _MeetingRowUpdate implements MeetingRowUpdate {
  _MeetingRowUpdate(this._query);
  final TableQuery<models.MeetingRow> _query;
  @override
  Future<models.MeetingRow?> call(
    int key, {
    Object? title = _absent,
    Object? description = _absent,
    Object? location = _absent,
    Object? startsAt = _absent,
    Object? endsAt = _absent,
    Object? projectId = _absent,
    Object? organizerAdminId = _absent,
    Object? organizerUserId = _absent,
    Object? adminId = _absent,
    Object? createdAt = _absent,
    Object? updatedAt = _absent,
  }) => _query.updateById(key, {
    if (_provided(title)) "title": title,
    if (_provided(description)) "description": description,
    if (_provided(location)) "location": location,
    if (_provided(startsAt)) "startsAt": startsAt,
    if (_provided(endsAt)) "endsAt": endsAt,
    if (_provided(projectId)) "projectId": projectId,
    if (_provided(organizerAdminId)) "organizerAdminId": organizerAdminId,
    if (_provided(organizerUserId)) "organizerUserId": organizerUserId,
    if (_provided(adminId)) "adminId": adminId,
    if (_provided(createdAt)) "createdAt": createdAt,
    if (_provided(updatedAt)) "updatedAt": updatedAt,
  });
}

const _meetingAttendeesDefinition = TableDefinition("meeting_attendees", [
  ColumnDefinition(
    name: "id",
    field: "id",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: true,
    identity: true,
    unique: false,
  ),
  ColumnDefinition(
    name: "meeting_id",
    field: "meetingId",
    type: ScalarType.integer,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("meetings", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "attendee_admin_id",
    field: "attendeeAdminId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("admins", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "attendee_user_id",
    field: "attendeeUserId",
    type: ScalarType.integer,
    nullable: true,
    primaryKey: false,
    identity: false,
    unique: false,
    references: ForeignKey("users", "id", onDelete: "cascade"),
  ),
  ColumnDefinition(
    name: "is_required",
    field: "isRequired",
    type: ScalarType.boolean,
    nullable: false,
    primaryKey: false,
    identity: false,
    unique: false,
  ),
]);
models.MeetingAttendeeRow _decodeMeetingAttendeeRow(List<Object?> row) =>
    models.MeetingAttendeeRow(
      id: decodeValue<int>(row[0]),
      meetingId: decodeValue<int>(row[1]),
      attendeeAdminId: row[2] == null ? null : decodeValue<int>(row[2]),
      attendeeUserId: row[3] == null ? null : decodeValue<int>(row[3]),
      isRequired: decodeValue<bool>(row[4]),
    );

/// An immutable query over the meeting_attendees table.
final class MeetingAttendeeRowTable {
  MeetingAttendeeRowTable._(this._query);
  final TableQuery<models.MeetingAttendeeRow> _query;

  /// Creates one row. Omitted fields use database defaults; null is retained.
  ///
  /// Requires an unfiltered, unordered query without pagination. SQL errors
  /// propagate and roll back an enclosing explicit transaction.
  MeetingAttendeeRowCreate get create => _MeetingAttendeeRowCreate(_query);

  /// Updates supplied fields by primary key and the current where scope.
  ///
  /// Omitted fields are unchanged. Returns null when the key and where scope do
  /// not match. Empty updates, ordering and pagination fail before SQL.
  MeetingAttendeeRowUpdate get update => _MeetingAttendeeRowUpdate(_query);

  /// Fetches a row by its primary key.
  Future<models.MeetingAttendeeRow?> get(int id) => _query.get(id);

  /// Deletes a row by primary key and returns its affected row count.
  Future<int> delete(int id) => _query.deleteById(id);

  /// Fetches all matching full model rows.
  Future<List<models.MeetingAttendeeRow>> all() => _query.all();

  /// Counts rows in this scope, including limit and offset, in one SELECT.
  /// Count the unpaged filter scope to get a total before pagination.
  Future<int> count() => _query.count();

  /// Reads bounded batches within an active transaction scope.
  Stream<models.MeetingAttendeeRow> stream({int fetchSize = 500}) =>
      _query.stream(fetchSize: fetchSize);

  /// Adds field predicates joined by AND.
  MeetingAttendeeRowTable where({
    Filter<int>? id,
    Filter<int>? meetingId,
    Filter<int?>? attendeeAdminId,
    Filter<int?>? attendeeUserId,
    Filter<bool>? isRequired,
  }) => MeetingAttendeeRowTable._(
    _query.whereFields({
      "id": ?id,
      "meetingId": ?meetingId,
      "attendeeAdminId": ?attendeeAdminId,
      "attendeeUserId": ?attendeeUserId,
      "isRequired": ?isRequired,
    }),
  );

  /// Adds field predicates joined by OR, combined with earlier filters by AND.
  /// An empty group fails before SQL. Field types and nullability are retained.
  MeetingAttendeeRowTable whereAny({
    Filter<int>? id,
    Filter<int>? meetingId,
    Filter<int?>? attendeeAdminId,
    Filter<int?>? attendeeUserId,
    Filter<bool>? isRequired,
  }) => MeetingAttendeeRowTable._(
    _query.whereAnyFields({
      "id": ?id,
      "meetingId": ?meetingId,
      "attendeeAdminId": ?attendeeAdminId,
      "attendeeUserId": ?attendeeUserId,
      "isRequired": ?isRequired,
    }),
  );

  /// Adds one ordering field. Chain calls for multiple ordering fields.
  MeetingAttendeeRowTable orderBy({
    Direction? id,
    Direction? meetingId,
    Direction? attendeeAdminId,
    Direction? attendeeUserId,
    Direction? isRequired,
  }) => MeetingAttendeeRowTable._(
    _query.orderByFields({
      "id": ?id,
      "meetingId": ?meetingId,
      "attendeeAdminId": ?attendeeAdminId,
      "attendeeUserId": ?attendeeUserId,
      "isRequired": ?isRequired,
    }),
  );

  /// Limits result rows; negative limits fail before SQL execution.
  MeetingAttendeeRowTable limit(int count) =>
      MeetingAttendeeRowTable._(_query.limit(count));

  /// Skips result rows; negative offsets fail before SQL execution.
  MeetingAttendeeRowTable offset(int count) =>
      MeetingAttendeeRowTable._(_query.offset(count));

  /// Executes a statically registered selection; unknown types fail before SQL.
  Future<List<T>> select<T>() {
    if (T == models.MeetingAttendeeRow) {
      return _query.all().then((rows) => rows.cast<T>());
    }

    throw ArgumentError(
      'Unregistered selection type $T for '
      "meeting_attendees.",
    );
  }
}

/// Typed creation arguments for meeting_attendees.
abstract interface class MeetingAttendeeRowCreate {
  /// Returns the single inserted row; SQL failures propagate.
  Future<models.MeetingAttendeeRow> call({
    required int meetingId,
    int? attendeeAdminId,
    int? attendeeUserId,
    required bool isRequired,
  });
}

final class _MeetingAttendeeRowCreate implements MeetingAttendeeRowCreate {
  _MeetingAttendeeRowCreate(this._query);
  final TableQuery<models.MeetingAttendeeRow> _query;
  @override
  Future<models.MeetingAttendeeRow> call({
    Object? meetingId = _absent,
    Object? attendeeAdminId = _absent,
    Object? attendeeUserId = _absent,
    Object? isRequired = _absent,
  }) => _query.insert({
    if (_provided(meetingId)) "meetingId": meetingId,
    if (_provided(attendeeAdminId)) "attendeeAdminId": attendeeAdminId,
    if (_provided(attendeeUserId)) "attendeeUserId": attendeeUserId,
    if (_provided(isRequired)) "isRequired": isRequired,
  });
}

/// Typed partial update arguments for meeting_attendees.
abstract interface class MeetingAttendeeRowUpdate {
  /// Returns the updated row, or null when key and where scope do not match.
  Future<models.MeetingAttendeeRow?> call(
    int key, {
    int meetingId,
    int? attendeeAdminId,
    int? attendeeUserId,
    bool isRequired,
  });
}

final class _MeetingAttendeeRowUpdate implements MeetingAttendeeRowUpdate {
  _MeetingAttendeeRowUpdate(this._query);
  final TableQuery<models.MeetingAttendeeRow> _query;
  @override
  Future<models.MeetingAttendeeRow?> call(
    int key, {
    Object? meetingId = _absent,
    Object? attendeeAdminId = _absent,
    Object? attendeeUserId = _absent,
    Object? isRequired = _absent,
  }) => _query.updateById(key, {
    if (_provided(meetingId)) "meetingId": meetingId,
    if (_provided(attendeeAdminId)) "attendeeAdminId": attendeeAdminId,
    if (_provided(attendeeUserId)) "attendeeUserId": attendeeUserId,
    if (_provided(isRequired)) "isRequired": isRequired,
  });
}
