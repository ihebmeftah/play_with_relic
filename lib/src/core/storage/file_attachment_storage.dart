import 'dart:io';
import 'dart:math';

import '../../services/attachment_storage.dart';

/// Keeps attachments as files in [directory] (`UPLOADS_DIR/attachments`).
/// Keys are 32 random hex chars without an extension, so they can't be
/// guessed, walk the file system or be executed by type.
class FileAttachmentStorage implements AttachmentStorage {
  FileAttachmentStorage(this.directory);

  final Directory directory;
  static final _random = Random.secure();
  static final _validKey = RegExp(r'^[0-9a-f]{32}$');

  @override
  Future<String> save(List<int> bytes) async {
    final key = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await directory.create(recursive: true);
    await File('${directory.path}/$key').writeAsBytes(bytes, flush: true);
    return key;
  }

  @override
  Future<List<int>?> read(String key) async {
    if (!_validKey.hasMatch(key)) return null;
    final file = File('${directory.path}/$key');
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> delete(String key) async {
    if (!_validKey.hasMatch(key)) return;
    try {
      await File('${directory.path}/$key').delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
