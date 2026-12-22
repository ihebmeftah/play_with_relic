import 'dart:io';
import 'dart:math';

import '../../services/avatar_storage.dart';

/// Keeps profile photos as files in [directory] (`UPLOADS_DIR/avatars`).
/// Names are 32 random hex chars + extension, so they can't be guessed or
/// used to walk the file system.
class FileAvatarStorage implements AvatarStorage {
  FileAvatarStorage(this.directory);

  final Directory directory;
  static final _random = Random.secure();
  static final _validName = RegExp(r'^[0-9a-f]{32}\.(png|jpg|gif|webp)$');

  @override
  Future<String> save(List<int> bytes, ImageType type) async {
    final id = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final name = '$id.${type.extension}';
    await directory.create(recursive: true);
    await File('${directory.path}/$name').writeAsBytes(bytes, flush: true);
    return name;
  }

  @override
  Future<List<int>?> read(String name) async {
    if (!_validName.hasMatch(name)) return null;
    final file = File('${directory.path}/$name');
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> delete(String name) async {
    if (!_validName.hasMatch(name)) return;
    try {
      await File('${directory.path}/$name').delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
