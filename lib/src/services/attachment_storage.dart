/// Where attachment files are kept, addressed by an opaque key that the
/// storage picks; services know nothing about disks or buckets.
abstract interface class AttachmentStorage {
  /// Stores [bytes] and returns their key (unique, unguessable).
  Future<String> save(List<int> bytes);

  /// The file's bytes, or `null` if there is no such file.
  Future<List<int>?> read(String key);

  /// Deletes the file; a missing file is fine.
  Future<void> delete(String key);
}

/// The audio type of [bytes] from their first bytes, for the containers
/// browsers record or play (WebM, Ogg, MP4/M4A, WAV, MP3), or `null`.
String? sniffAudio(List<int> bytes) {
  bool at(int offset, List<int> magic) =>
      bytes.length >= offset + magic.length &&
      Iterable<int>.generate(magic.length)
          .every((i) => bytes[offset + i] == magic[i]);
  if (at(0, const [0x1A, 0x45, 0xDF, 0xA3])) return 'audio/webm';
  if (at(0, 'OggS'.codeUnits)) return 'audio/ogg';
  if (at(4, 'ftyp'.codeUnits)) return 'audio/mp4';
  if (at(0, 'RIFF'.codeUnits) && at(8, 'WAVE'.codeUnits)) return 'audio/wav';
  if (at(0, 'ID3'.codeUnits)) return 'audio/mpeg';
  // MPEG audio frame sync (11 bits).
  if (bytes.length > 1 && bytes[0] == 0xFF && bytes[1] & 0xE0 == 0xE0) {
    return 'audio/mpeg';
  }
  return null;
}
