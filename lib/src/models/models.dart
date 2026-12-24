import 'package:orm/schema.dart';

// Table definitions for `package:orm`. This library is the single input of
// `make gen-orm`, which writes `database/app_database.db.dart` (typed client)
// and `database/app_database.snapshot.dart` (schema snapshot for migrations).
//
// Row classes are named `XxxRow` so they never clash with domain entities.
// Repositories map them to entities; nothing above repositories sees them.

/// `admins` table: accounts that manage users.
@Table('admins')
final class const AdminRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  @Unique() required final String email,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,

  /// bcrypt hash — the plain password is never stored.
  @Column(name: 'password_hash') required final String passwordHash,

  /// Profile photo: a file name in the avatar storage. `null` = none.
  final String? avatar,
});

/// `users` table. Every user belongs to one admin (`admin_id`).
@Table('users')
final class const UserRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  @Unique() required final String email,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,

  /// bcrypt hash — the plain password is never stored.
  @Column(name: 'password_hash') required final String passwordHash,

  /// The admin who owns this user; deleting the admin deletes their users.
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,

  /// Optional department (of the same admin). Deleting the department
  /// keeps the user and clears this.
  @Column(name: 'department_id')
  @References('departments', onDelete: 'set null')
  final int? departmentId,

  /// `false` = deactivated by their admin: can't sign in, sessions ended.
  @Column(name: 'is_active', defaultValue: true) required final bool isActive,

  /// Last time the user was connected to the app (realtime socket opened
  /// or closed). `null` = never.
  @Column(name: 'last_seen_at') final DateTime? lastSeenAt,

  /// Profile photo: a file name in the avatar storage. `null` = none.
  final String? avatar,

  /// Comma-separated `Permission` keys (`projects.create,inbox`). Existing
  /// users get `inbox` (what they could do before permissions existed).
  @Column(defaultValue: 'inbox') required final String permissions,
});

/// `refresh_tokens` table: long-lived, single-use tokens that buy a new
/// access token. Only a SHA-256 hash is stored. Exactly one of [adminId] /
/// [userId] is set (the account it belongs to).
@Table('refresh_tokens')
final class const RefreshTokenRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  @Column(name: 'token_hash') @Unique() required final String tokenHash,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  final int? adminId,
  @Column(name: 'user_id')
  @References('users', onDelete: 'cascade')
  final int? userId,
  @Column(name: 'expires_at') required final DateTime expiresAt,
  @Column(name: 'created_at') required final DateTime createdAt,

  /// Set when the token is used (rotated) or the session logs out.
  @Column(name: 'revoked_at') final DateTime? revokedAt,

  /// The sign-in (device) this token belongs to. Rotation keeps it.
  @Column(name: 'session_id')
  @References('sessions', onDelete: 'cascade')
  required final int sessionId,
});

/// `sessions` table: one row per sign-in (a browser or device). Its refresh
/// tokens rotate inside it; access tokens carry its id (`sid` claim), so
/// ending a session ([revokedAt]) cuts that device off at once. Exactly one
/// of [adminId] / [userId] is set.
@Table('sessions')
final class const SessionRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  final int? adminId,
  @Column(name: 'user_id')
  @References('users', onDelete: 'cascade')
  final int? userId,

  /// Raw `User-Agent` of the last sign-in/refresh (parsed when read).
  @Column(name: 'user_agent') final String? userAgent,
  @Column(name: 'ip_address') final String? ipAddress,

  /// Human-readable place for [ipAddress] ("Paris, France"), when known.
  final String? location,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'last_active_at') required final DateTime lastActiveAt,

  /// When the latest refresh token runs out.
  @Column(name: 'expires_at') required final DateTime expiresAt,

  /// Set by sign-out, force sign-out from another device, or a password
  /// change.
  @Column(name: 'revoked_at') final DateTime? revokedAt,
});

/// `departments` table: groups of users, owned by one admin. Names are
/// unique per admin (checked in `DepartmentService`).
@Table('departments')
final class const DepartmentRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  final String? description,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,
});

/// `projects` table, owned by one admin. [status] / [priority] hold the
/// enum names of `ProjectStatus` / `ProjectPriority`; dates are calendar
/// days stored as UTC midnight.
@Table('projects')
final class const ProjectRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String name,
  final String? description,
  required final String status,
  required final String priority,
  @Column(name: 'start_date') final DateTime? startDate,
  @Column(name: 'due_date') final DateTime? dueDate,
  @Column(name: 'department_id')
  @References('departments', onDelete: 'set null')
  final int? departmentId,

  /// Project lead: one of the admin's users.
  @Column(name: 'lead_id')
  @References('users', onDelete: 'set null')
  final int? leadId,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,
});

/// `tasks` table, owned by one admin. [status] / [priority] hold the enum
/// names of `TaskStatus` / `TaskPriority`; [dueDate] is a calendar day
/// stored as UTC midnight. A task may stand alone ([projectId] `null`);
/// deleting its project deletes it.
@Table('tasks')
final class const TaskRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String title,
  final String? description,
  required final String status,
  required final String priority,
  @Column(name: 'due_date') final DateTime? dueDate,
  @Column(name: 'project_id')
  @References('projects', onDelete: 'cascade')
  final int? projectId,

  /// One of the admin's users.
  @Column(name: 'assignee_id')
  @References('users', onDelete: 'set null')
  final int? assigneeId,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,
});

/// `messages` table: direct messages between two accounts of the same
/// workspace ([orgAdminId] = the admin who owns it). Exactly one of
/// `sender_admin_id` / `sender_user_id` is set, and likewise for the
/// recipient. [conversationKey] is the sorted pair of account keys
/// (`admin:1|user:5`), so one conversation is one equality lookup.
/// [readAt] is set when the recipient sees it.
@Table('messages')
final class const MessageRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  @Column(name: 'org_admin_id')
  @References('admins', onDelete: 'cascade')
  required final int orgAdminId,
  @Column(name: 'conversation_key') required final String conversationKey,
  @Column(name: 'sender_admin_id')
  @References('admins', onDelete: 'cascade')
  final int? senderAdminId,
  @Column(name: 'sender_user_id')
  @References('users', onDelete: 'cascade')
  final int? senderUserId,
  @Column(name: 'recipient_admin_id')
  @References('admins', onDelete: 'cascade')
  final int? recipientAdminId,
  @Column(name: 'recipient_user_id')
  @References('users', onDelete: 'cascade')
  final int? recipientUserId,
  required final String body,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'read_at') final DateTime? readAt,

  /// Set when the sender deleted it: the row stays (a "deleted" marker in
  /// the conversation) but its content is never sent to clients again.
  @Column(name: 'deleted_at') final DateTime? deletedAt,
});

/// `attachments` table: an uploaded file or voice recording ([kind] = the
/// name of an `AttachmentKind`). At most one of [projectId] / [taskId] /
/// [messageId] is set; none = "staged": uploaded, not attached yet (only its
/// uploader can use it; swept after a day). The bytes live in the
/// attachment storage under [storageKey].
@Table('attachments')
final class const AttachmentRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,
  @Column(name: 'uploader_admin_id')
  @References('admins', onDelete: 'set null')
  final int? uploaderAdminId,
  @Column(name: 'uploader_user_id')
  @References('users', onDelete: 'set null')
  final int? uploaderUserId,
  @Column(name: 'project_id')
  @References('projects', onDelete: 'cascade')
  final int? projectId,
  @Column(name: 'task_id')
  @References('tasks', onDelete: 'cascade')
  final int? taskId,
  @Column(name: 'message_id')
  @References('messages', onDelete: 'cascade')
  final int? messageId,
  required final String kind,
  @Column(name: 'file_name') required final String fileName,
  @Column(name: 'content_type') required final String contentType,

  /// Bytes.
  required final int size,

  /// Voice recordings: length in milliseconds, as measured by the client.
  @Column(name: 'duration_ms') final int? durationMs,
  @Column(name: 'storage_key') @Unique() required final String storageKey,
  @Column(name: 'created_at') required final DateTime createdAt,
});

/// `meetings` table: a scheduled meeting of the workspace [adminId].
/// Whoever organised it is in `organizer_admin_id` / `organizer_user_id`
/// (neither = that user was deleted). [startsAt] / [endsAt] are instants.
@Table('meetings')
final class const MeetingRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  required final String title,
  final String? description,

  /// A room or a link.
  final String? location,
  @Column(name: 'starts_at') required final DateTime startsAt,
  @Column(name: 'ends_at') required final DateTime endsAt,
  @Column(name: 'project_id')
  @References('projects', onDelete: 'set null')
  final int? projectId,
  @Column(name: 'organizer_admin_id')
  @References('admins', onDelete: 'cascade')
  final int? organizerAdminId,
  @Column(name: 'organizer_user_id')
  @References('users', onDelete: 'set null')
  final int? organizerUserId,
  @Column(name: 'admin_id')
  @References('admins', onDelete: 'cascade')
  required final int adminId,
  @Column(name: 'created_at') required final DateTime createdAt,
  @Column(name: 'updated_at') final DateTime? updatedAt,
});

/// `meeting_attendees` table: who is invited to a meeting. Exactly one of
/// [attendeeAdminId] / [attendeeUserId] is set. [required] `false` = they
/// may skip it.
@Table('meeting_attendees')
final class const MeetingAttendeeRow({
  @PrimaryKey(autoIncrement: true) required final int id,
  @Column(name: 'meeting_id')
  @References('meetings', onDelete: 'cascade')
  required final int meetingId,
  @Column(name: 'attendee_admin_id')
  @References('admins', onDelete: 'cascade')
  final int? attendeeAdminId,
  @Column(name: 'attendee_user_id')
  @References('users', onDelete: 'cascade')
  final int? attendeeUserId,
  @Column(name: 'is_required') required final bool isRequired,
});
