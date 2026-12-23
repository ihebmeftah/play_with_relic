import 'dart:typed_data';

import 'media_stub.dart' if (dart.library.js_interop) 'media_web.dart' as impl;

// Browser media behind interfaces, so screens and tests never touch
// `package:web` (which doesn't compile for the test VM).

/// A finished microphone recording.
class VoiceRecording {
  const VoiceRecording({
    required this.bytes,
    required this.mimeType,
    required this.duration,
  });

  final Uint8List bytes;

  /// `audio/webm`, `audio/mp4` (Safari) or `audio/ogg`.
  final String mimeType;
  final Duration duration;
}

/// Why recording can't start; [message] is meant for the user.
class VoiceRecorderException implements Exception {
  const VoiceRecorderException(this.message);

  final String message;

  @override
  String toString() => 'VoiceRecorderException: $message';
}

/// Records the microphone, one recording at a time.
abstract interface class VoiceRecorder {
  /// The browser implementation.
  factory VoiceRecorder.platform() => impl.createVoiceRecorder();

  /// Asks for the microphone if needed and starts. Throws
  /// [VoiceRecorderException] (refused, no microphone, insecure page).
  Future<void> start();

  /// Ends the recording and releases the microphone; `null` if nothing was
  /// recorded.
  Future<VoiceRecording?> stop();

  /// Drops the recording, or a [start] still waiting for permission.
  void cancel();
}

/// Plays one audio clip at a time.
abstract interface class ClipPlayer {
  /// The browser implementation.
  factory ClipPlayer.platform() => impl.createClipPlayer();

  /// Plays [bytes] from the start, replacing the current clip. Throws if
  /// the browser can't play it.
  Future<void> play(
    Uint8List bytes,
    String mimeType, {
    required void Function(Duration position) onPosition,
    required void Function() onEnded,
  });
  void pause();
  Future<void> resume();
  void stop();
}

/// Saves bytes as a file on the user's device (a browser download).
abstract interface class FileSaver {
  /// The browser implementation.
  factory FileSaver.platform() => impl.createFileSaver();

  void save(Uint8List bytes, String fileName);
}
