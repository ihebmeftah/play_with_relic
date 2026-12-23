import '../core/exceptions/app_exception.dart';
import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../repositories/attachment_repository.dart';
import 'attachment_storage.dart';

/// Attachments of each target, by target id.
typedef AttachmentsById = Map<int, List<Attachment>>;

/// An attachment with its bytes, for a download.
typedef AttachmentContent = ({Attachment attachment, List<int> bytes});

/// Files and voice recordings on projects, tasks and messages.
///
/// Two steps: [upload] stores a *staged* file that only its uploader can
/// use, then creating or updating the project / task / message attaches it
/// ([staged] checks the ids, [link] attaches). Who may read or change the
/// target is that service's rule, so this one never decides access to an
/// attached file. Staged files nobody attached are swept after
/// [stagedTtl]. Knows nothing about HTTP.
class AttachmentService {
  AttachmentService(
    this._attachments,
    this._storage, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final AttachmentRepository _attachments;
  final AttachmentStorage _storage;
  final DateTime Function() _now;

  /// Largest accepted file.
  static const maxBytes = 25 * 1024 * 1024;
  static const maxFileNameLength = 200;
  static const stagedTtl = Duration(days: 1);

  static final _contentType = RegExp(
    r'^[a-z0-9][a-z0-9!#$&^_.+-]{0,80}/[a-z0-9][a-z0-9!#$&^_.+-]{0,80}$',
  );

  /// Stores [bytes] as a staged attachment of [me] in workspace [orgId].
  /// A [AttachmentKind.voice] must really be audio (checked from its
  /// bytes: 422 `file`).
  Future<Attachment> upload(
    AccountRef me,
    int orgId, {
    required List<int> bytes,
    required AttachmentKind kind,
    String? fileName,
    String? contentType,
    int? durationMs,
  }) async {
    if (bytes.isEmpty) {
      throw const ValidationException({'file': 'The file is empty'});
    }
    if (bytes.length > maxBytes) {
      throw const ValidationException({'file': 'Must be 25 MB or smaller'});
    }
    if (durationMs != null && durationMs < 0) {
      throw const ValidationException({'durationMs': 'Must not be negative'});
    }
    final String type;
    if (kind == AttachmentKind.voice) {
      type =
          sniffAudio(bytes) ??
          (throw const ValidationException({'file': 'Not an audio recording'}));
    } else {
      final claimed = contentType?.toLowerCase() ?? '';
      type = _contentType.hasMatch(claimed)
          ? claimed
          : 'application/octet-stream';
    }
    await _sweep();
    final key = await _storage.save(bytes);
    try {
      return await _attachments.create(
        Attachment(
          id: 0,
          adminId: orgId,
          uploader: me,
          kind: kind,
          fileName: cleanFileName(fileName, kind),
          contentType: type,
          size: bytes.length,
          durationMs: kind == AttachmentKind.voice ? durationMs : null,
          storageKey: key,
          createdAt: _now(),
        ),
      );
    } catch (_) {
      await _storage.delete(key);
      rethrow;
    }
  }

  /// Deletes [me]'s staged attachment [id]; anything else is 404.
  Future<void> discard(AccountRef me, int id) async {
    final found = await _attachments.findById(id);
    if (found == null || !found.isStaged || found.uploader != me) {
      throw NotFoundException('Attachment $id not found');
    }
    await _deleteAll([found]);
  }

  /// [ids] as [me]'s staged attachments, ready to [link]. Any that isn't
  /// one (unknown, someone else's, already attached) is 422 on [field].
  Future<List<Attachment>> staged(
    AccountRef me,
    List<int> ids, {
    String field = 'attachmentIds',
  }) async {
    if (ids.isEmpty) return const [];
    final wanted = ids.toSet();
    final found = [
      for (final a in await _attachments.findByIds(wanted))
        if (a.isStaged && a.uploader == me) a,
    ];
    _ensureAll(wanted, found, field);
    return found;
  }

  /// Attaches [attachments] (from [staged]) to [target] [targetId].
  Future<void> link(
    List<Attachment> attachments,
    AttachmentTarget target,
    int targetId,
  ) => _attachments.link({for (final a in attachments) a.id}, target, targetId);

  /// Adds [me]'s staged uploads [add] to [target] [targetId] and deletes
  /// its attachments [remove]. Checks every id before changing anything
  /// (422 on `addAttachmentIds` / `removeAttachmentIds`).
  Future<void> change(
    AccountRef me,
    AttachmentTarget target,
    int targetId, {
    required List<int> add,
    required List<int> remove,
  }) async {
    if (add.isEmpty && remove.isEmpty) return;
    final added = await staged(me, add, field: 'addAttachmentIds');
    final wanted = remove.toSet();
    final removed = [
      for (final a in await _attachments.findByIds(wanted))
        if (a.idOf(target) == targetId) a,
    ];
    _ensureAll(wanted, removed, 'removeAttachmentIds');
    await link(added, target, targetId);
    await _deleteAll(removed);
  }

  /// The attachments of every [target] in [ids]; ids without any are absent.
  Future<AttachmentsById> of(AttachmentTarget target, Iterable<int> ids) async {
    final byId = <int, List<Attachment>>{};
    for (final a in await _attachments.findFor(target, ids.toSet())) {
      (byId[a.idOf(target)!] ??= []).add(a);
    }
    return byId;
  }

  /// Attachment [id] of [target] [targetId] with its bytes; 404 otherwise.
  /// The caller must have checked access to the target.
  Future<AttachmentContent> content(
    AttachmentTarget target,
    int targetId,
    int id,
  ) async {
    final found = await _attachments.findById(id);
    if (found != null && found.idOf(target) == targetId) {
      final bytes = await _storage.read(found.storageKey);
      if (bytes != null) return (attachment: found, bytes: bytes);
    }
    throw NotFoundException('Attachment $id not found');
  }

  /// Runs [delete] (which removes rows by cascade), then deletes the files
  /// those rows pointed to. [keys] is read first, while the rows exist.
  Future<T> deletingFiles<T>(
    Future<List<String>> Function(AttachmentRepository repo) keys,
    Future<T> Function() delete,
  ) async {
    final doomed = await keys(_attachments);
    final result = await delete();
    for (final key in doomed) {
      await _storage.delete(key);
    }
    return result;
  }

  Future<void> _deleteAll(List<Attachment> attachments) async {
    await _attachments.delete({for (final a in attachments) a.id});
    for (final a in attachments) {
      await _storage.delete(a.storageKey);
    }
  }

  Future<void> _sweep() async {
    final cutoff = _now().subtract(stagedTtl);
    for (final key in await _attachments.deleteStagedBefore(cutoff)) {
      await _storage.delete(key);
    }
  }

  static void _ensureAll(Set<int> ids, List<Attachment> found, String field) {
    final missing = ids.difference({for (final a in found) a.id});
    if (missing.isNotEmpty) {
      throw ValidationException({
        field: 'Attachment ${missing.first} not found',
      });
    }
  }

  /// The last path segment of [name] without control characters, at most
  /// [maxFileNameLength] long (the extension is kept).
  static String cleanFileName(String? name, AttachmentKind kind) {
    final clean = (name ?? '')
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '')
        .trim();
    if (clean.isEmpty || clean == '.' || clean == '..') {
      return kind == AttachmentKind.voice ? 'Voice message' : 'file';
    }
    if (clean.length <= maxFileNameLength) return clean;
    final dot = clean.lastIndexOf('.');
    final ext = dot > 0 && clean.length - dot <= 12 ? clean.substring(dot) : '';
    return clean.substring(0, maxFileNameLength - ext.length) + ext;
  }
}
