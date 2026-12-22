import 'package:play_with_relic/src/services/avatar_storage.dart';

/// In-memory [AvatarStorage] for unit tests.
class FakeAvatarStorage implements AvatarStorage {
  final files = <String, List<int>>{};
  var _next = 1;

  @override
  Future<String> save(List<int> bytes, ImageType type) async {
    final name = 'avatar${_next++}.${type.extension}';
    files[name] = bytes;
    return name;
  }

  @override
  Future<List<int>?> read(String name) async => files[name];

  @override
  Future<void> delete(String name) async => files.remove(name);
}
