import 'package:play_with_relic/src/entities/account_ref.dart';
import 'package:play_with_relic/src/entities/attachment.dart';
import 'package:play_with_relic/src/entities/role.dart';
import 'package:play_with_relic/src/repositories/attachment_repository.dart';
import 'package:play_with_relic/src/services/attachment_service.dart';
import 'package:play_with_relic/src/services/attachment_storage.dart';

/// In-memory [AttachmentStorage] for unit tests.
class FakeAttachmentStorage implements AttachmentStorage {
  final files = <String, List<int>>{};
  var _next = 1;

  @override
  Future<String> save(List<int> bytes) async {
    final key = 'file${_next++}';
    files[key] = bytes;
    return key;
  }

  @override
  Future<List<int>?> read(String key) async => files[key];

  @override
  Future<void> delete(String key) async => files.remove(key);
}

/// In-memory [AttachmentRepository] for unit tests (no DB, no cascades).
class FakeAttachmentRepository implements AttachmentRepository {
  final rows = <int, Attachment>{};
  var _nextId = 1;

  @override
  Future<Attachment> create(Attachment a) async {
    final row = a.copyWith(id: _nextId++);
    return rows[row.id] = row;
  }

  @override
  Future<Attachment?> findById(int id) async => rows[id];

  @override
  Future<List<Attachment>> findByIds(Set<int> ids) async => [
    for (final a in rows.values)
      if (ids.contains(a.id)) a,
  ];

  @override
  Future<List<Attachment>> findFor(
    AttachmentTarget target,
    Set<int> targetIds,
  ) async => [
    for (final a in rows.values)
      if (targetIds.contains(a.idOf(target))) a,
  ];

  @override
  Future<void> link(Set<int> ids, AttachmentTarget target, int targetId) async {
    for (final id in ids) {
      final a = rows[id];
      if (a == null || !a.isStaged) continue;
      rows[id] = switch (target) {
        AttachmentTarget.project => a.copyWith(projectId: targetId),
        AttachmentTarget.task => a.copyWith(taskId: targetId),
        AttachmentTarget.message => a.copyWith(messageId: targetId),
      };
    }
  }

  @override
  Future<void> delete(Set<int> ids) async =>
      rows.removeWhere((id, _) => ids.contains(id));

  @override
  Future<List<String>> deleteStagedBefore(DateTime cutoff) async {
    final old = [
      for (final a in rows.values)
        if (a.isStaged && a.createdAt.isBefore(cutoff)) a,
    ];
    await delete({for (final a in old) a.id});
    return [for (final a in old) a.storageKey];
  }

  @override
  Future<List<String>> keysOfProject(int projectId) async => [
    for (final a in rows.values)
      if (a.projectId == projectId) a.storageKey,
  ];

  @override
  Future<List<String>> keysOfUserMessages(int userId) async => const [];
}

/// An [AttachmentService] over the fakes, for tests that don't look inside.
AttachmentService fakeAttachments() =>
    AttachmentService(FakeAttachmentRepository(), FakeAttachmentStorage());

/// Who calls, in service tests where it doesn't matter.
const testCaller = AccountRef(role: Role.admin, id: 1);
