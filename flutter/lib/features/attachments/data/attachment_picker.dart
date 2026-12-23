import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../models/attachment.dart';

/// Lets the user choose files of any type. Behind an interface so widget
/// tests can fake the browser's file dialog.
abstract interface class AttachmentPicker {
  /// The chosen files (none if cancelled). One over [DraftFile.maxBytes]
  /// is not read; its `problem` says why it is refused.
  Future<List<DraftFile>> pick();
}

class FilePickerAttachmentPicker implements AttachmentPicker {
  const FilePickerAttachmentPicker();

  @override
  Future<List<DraftFile>> pick() async {
    final files = await FilePicker.pickFiles();
    return [
      for (final f in files)
        if (f.lengthSync() ?? await f.length() case final size?
            when size > DraftFile.maxBytes)
          _draft(f, Uint8List(0), size)
        else
          _draft(f, await f.readAsBytes()),
    ];
  }

  static DraftFile _draft(PlatformFile f, Uint8List bytes, [int? size]) =>
      DraftFile(
        name: f.name,
        bytes: bytes,
        contentType: DraftFile.typeOf(f.name),
        size: size,
      );
}
