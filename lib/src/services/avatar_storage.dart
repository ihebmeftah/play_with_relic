/// Image formats accepted as profile photos, recognized by their first
/// bytes (the client's file name and content type are not trusted).
enum ImageType {
  png('png'),
  jpeg('jpg'),
  gif('gif'),
  webp('webp');

  const ImageType(this.extension);

  final String extension;

  /// `image/<subtype>`.
  String get subtype => this == jpeg ? 'jpeg' : name;

  static ImageType? fromExtension(String ext) =>
      values.where((t) => t.extension == ext).firstOrNull;

  /// The format of [bytes], or `null` if it isn't one of these.
  static ImageType? sniff(List<int> bytes) {
    bool at(int offset, List<int> magic) =>
        bytes.length >= offset + magic.length &&
        Iterable<int>.generate(magic.length)
            .every((i) => bytes[offset + i] == magic[i]);
    if (at(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return png;
    }
    if (at(0, const [0xFF, 0xD8, 0xFF])) return jpeg;
    if (at(0, const [0x47, 0x49, 0x46, 0x38])) return gif;
    if (at(0, const [0x52, 0x49, 0x46, 0x46]) &&
        at(8, const [0x57, 0x45, 0x42, 0x50])) {
      return webp;
    }
    return null;
  }
}

/// Where profile photos are kept. Files are addressed by an opaque name
/// that the storage picks; services know nothing about disks or buckets.
abstract interface class AvatarStorage {
  /// Stores [bytes] and returns the new file's name (unique, unguessable,
  /// ends with `.<type.extension>`).
  Future<String> save(List<int> bytes, ImageType type);

  /// The file's bytes, or `null` if there is no such file.
  Future<List<int>?> read(String name);

  /// Deletes the file; a missing file is fine.
  Future<void> delete(String name);
}
