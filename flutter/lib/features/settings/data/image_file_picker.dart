import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../models/settings_requests.dart';

/// Lets the user choose one image file. Behind an interface so widget
/// tests can fake the browser's file dialog.
abstract interface class ImageFilePicker {
  /// The chosen image, or `null` if the user cancelled. A file over
  /// [PickedImage.maxBytes] is not read: its `bytes` are empty and its
  /// `size` tells why it is refused.
  Future<PickedImage?> pick();
}

/// [ImageFilePicker] on `package:file_picker` (the browser file dialog
/// on web).
class FilePickerImagePicker implements ImageFilePicker {
  const FilePickerImagePicker();

  @override
  Future<PickedImage?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: PickedImage.extensions,
    );
    if (file == null) return null;
    final size = file.lengthSync() ?? await file.length();
    if (size != null && size > PickedImage.maxBytes) {
      return PickedImage(name: file.name, bytes: Uint8List(0), size: size);
    }
    return PickedImage(name: file.name, bytes: await file.readAsBytes());
  }
}
