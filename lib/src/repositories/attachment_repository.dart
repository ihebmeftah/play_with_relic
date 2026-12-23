import 'package:orm/query.dart';

import '../database/connection.dart';
import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../entities/role.dart';
import '../models/models.dart';

/// Data-access contract for attachments (the rows; the bytes are in the
/// `AttachmentStorage`).
abstract interface class AttachmentRepository {
  /// Inserts [attachment] (its `id`/`createdAt` are ignored).
  Future<Attachment> create(Attachment attachment);
  Future<Attachment?> findById(int id);

  /// Existing rows among [ids], in upload order.
  Future<List<Attachment>> findByIds(Set<int> ids);

  /// Everything attached to the [target]s [targetIds], in upload order.
  Future<List<Attachment>> findFor(AttachmentTarget target, Set<int> targetIds);

  /// Attaches the still-staged ones among [ids] to [target] [targetId].
  Future<void> link(Set<int> ids, AttachmentTarget target, int targetId);

  Future<void> delete(Set<int> ids);

  /// Deletes staged rows uploaded before [cutoff]; returns their storage
  /// keys.
  Future<List<String>> deleteStagedBefore(DateTime cutoff);

  /// Storage keys that disappear with a project: its own and its tasks'.
  Future<List<String>> keysOfProject(int projectId);

  /// Storage keys that disappear with a user: those of every message they
  /// sent or received.
  Future<List<String>> keysOfUserMessages(int userId);
}

/// PostgreSQL implementation using `package:orm`.
class OrmAttachmentRepository implements AttachmentRepository {
  OrmAttachmentRepository(this._db);

  final AppDatabase _db;

  static const _staged =
      '"project_id" IS NULL AND "task_id" IS NULL AND "message_id" IS NULL';

  @override
  Future<Attachment> create(Attachment a) async {
    final uploader = a.uploader;
    final row = await _db.attachments.create(
      adminId: a.adminId,
      uploaderAdminId: uploader?.role == Role.admin ? uploader!.id : null,
      uploaderUserId: uploader?.role == Role.user ? uploader!.id : null,
      projectId: a.projectId,
      taskId: a.taskId,
      messageId: a.messageId,
      kind: a.kind.name,
      fileName: a.fileName,
      contentType: a.contentType,
      size: a.size,
      durationMs: a.durationMs,
      storageKey: a.storageKey,
      createdAt: DateTime.now(),
    );
    return row.toEntity();
  }

  @override
  Future<Attachment?> findById(int id) async =>
      (await _db.attachments.get(id))?.toEntity();

  @override
  Future<List<Attachment>> findByIds(Set<int> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _db.attachments
        .where(id: oneOf(ids.toList()))
        .orderBy(id: asc)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<Attachment>> findFor(
    AttachmentTarget target,
    Set<int> targetIds,
  ) async {
    if (targetIds.isEmpty) return const [];
    final ids = oneOf<int?>(targetIds.toList());
    final rows = await _db.attachments
        .where(
          projectId: target == AttachmentTarget.project ? ids : null,
          taskId: target == AttachmentTarget.task ? ids : null,
          messageId: target == AttachmentTarget.message ? ids : null,
        )
        .orderBy(id: asc)
        .all();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<void> link(Set<int> ids, AttachmentTarget target, int targetId) async {
    if (ids.isEmpty) return;
    final column = switch (target) {
      AttachmentTarget.project => 'project_id',
      AttachmentTarget.task => 'task_id',
      AttachmentTarget.message => 'message_id',
    };
    await _db.session.run(
      'UPDATE "attachments" SET "$column" = \$1 '
      'WHERE "id" IN (${_placeholders(ids, 2)}) AND $_staged',
      parameters: [targetId, ...ids],
    );
  }

  @override
  Future<void> delete(Set<int> ids) async {
    if (ids.isEmpty) return;
    await _db.session.run(
      'DELETE FROM "attachments" WHERE "id" IN (${_placeholders(ids, 1)})',
      parameters: [...ids],
    );
  }

  @override
  Future<List<String>> deleteStagedBefore(DateTime cutoff) => _keys(
    'DELETE FROM "attachments" WHERE $_staged AND "created_at" < \$1 '
    'RETURNING "storage_key"',
    cutoff,
  );

  @override
  Future<List<String>> keysOfProject(int projectId) => _keys(
    'SELECT "storage_key" FROM "attachments" WHERE "project_id" = \$1 '
    'OR "task_id" IN (SELECT "id" FROM "tasks" WHERE "project_id" = \$1)',
    projectId,
  );

  @override
  Future<List<String>> keysOfUserMessages(int userId) => _keys(
    'SELECT "storage_key" FROM "attachments" WHERE "message_id" IN '
    '(SELECT "id" FROM "messages" '
    'WHERE "sender_user_id" = \$1 OR "recipient_user_id" = \$1)',
    userId,
  );

  Future<List<String>> _keys(String sql, Object parameter) async {
    final result = await _db.session.run(sql, parameters: [parameter]);
    return [for (final row in result.rows) row[0] as String];
  }

  /// `$first, $first+1, …`, one per id.
  static String _placeholders(Set<int> ids, int first) =>
      [for (var i = 0; i < ids.length; i++) '\$${first + i}'].join(', ');
}

extension on AttachmentRow {
  Attachment toEntity() => Attachment(
    id: id,
    adminId: adminId,
    uploader: uploaderAdminId != null
        ? AccountRef(role: Role.admin, id: uploaderAdminId!)
        : uploaderUserId != null
        ? AccountRef(role: Role.user, id: uploaderUserId!)
        : null,
    projectId: projectId,
    taskId: taskId,
    messageId: messageId,
    kind: AttachmentKind.values.byName(kind),
    fileName: fileName,
    contentType: contentType,
    size: size,
    durationMs: durationMs,
    storageKey: storageKey,
    createdAt: createdAt,
  );
}
