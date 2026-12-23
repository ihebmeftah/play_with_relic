import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'media.dart';

VoiceRecorder createVoiceRecorder() => _WebVoiceRecorder();
ClipPlayer createClipPlayer() => _WebClipPlayer();
FileSaver createFileSaver() => _WebFileSaver();

/// [VoiceRecorder] on `MediaRecorder`.
class _WebVoiceRecorder implements VoiceRecorder {
  static const _formats = [
    'audio/webm;codecs=opus',
    'audio/mp4',
    'audio/ogg;codecs=opus',
  ];

  web.MediaStream? _stream;
  web.MediaRecorder? _recorder;
  final _chunks = <web.Blob>[];
  final _clock = Stopwatch();

  /// Bumped by every start/cancel, so a permission answer that arrives
  /// after a cancel is dropped.
  var _run = 0;

  @override
  Future<void> start() async {
    cancel();
    final run = _run;
    // Browsers only expose the microphone on https (or localhost).
    if (!web.window.isSecureContext) {
      throw const VoiceRecorderException('Recording needs a secure page.');
    }
    final web.MediaStream stream;
    try {
      stream = await web.window.navigator.mediaDevices
          .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
          .toDart;
    } catch (e) {
      final reason = '$e';
      throw VoiceRecorderException(
        reason.contains('NotAllowed')
            ? 'Allow microphone access in your browser, then try again.'
            : reason.contains('NotFound')
            ? 'No microphone was found.'
            : 'The microphone could not be opened.',
      );
    }
    if (run != _run) {
      _release(stream);
      return;
    }
    _stream = stream;
    try {
      final format = _formats
          .where((f) => web.MediaRecorder.isTypeSupported(f))
          .firstOrNull;
      final recorder = format == null
          ? web.MediaRecorder(stream)
          : web.MediaRecorder(
              stream,
              web.MediaRecorderOptions(mimeType: format),
            );
      recorder.ondataavailable = ((web.BlobEvent e) {
        if (run == _run && e.data.size > 0) _chunks.add(e.data);
      }).toJS;
      recorder.start();
      _recorder = recorder;
    } catch (_) {
      cancel();
      throw const VoiceRecorderException("This browser can't record audio.");
    }
    _clock
      ..reset()
      ..start();
  }

  @override
  Future<VoiceRecording?> stop() async {
    final recorder = _recorder;
    if (recorder == null) {
      cancel();
      return null;
    }
    final run = _run;
    _clock.stop();
    if (recorder.state != 'inactive') {
      final stopped = Completer<void>();
      recorder.onstop = ((web.Event _) => stopped.complete()).toJS;
      recorder.stop();
      await stopped.future;
    }
    if (run != _run) return null;
    final type = recorder.mimeType.split(';').first;
    final blob = web.Blob(_chunks.toJS, web.BlobPropertyBag(type: type));
    final duration = _clock.elapsed;
    cancel();
    if (blob.size == 0) return null;
    final buffer = await blob.arrayBuffer().toDart;
    return VoiceRecording(
      bytes: buffer.toDart.asUint8List(),
      mimeType: type.isEmpty ? 'audio/webm' : type,
      duration: duration,
    );
  }

  @override
  void cancel() {
    _run++;
    final recorder = _recorder;
    _recorder = null;
    if (recorder != null && recorder.state != 'inactive') recorder.stop();
    if (_stream case final stream?) _release(stream);
    _stream = null;
    _chunks.clear();
    _clock.stop();
  }

  /// Turns the browser's "recording" indicator off.
  static void _release(web.MediaStream stream) {
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }
}

/// [ClipPlayer] on an `<audio>` element fed by a blob URL.
class _WebClipPlayer implements ClipPlayer {
  web.HTMLAudioElement? _audio;
  String? _url;

  @override
  Future<void> play(
    Uint8List bytes,
    String mimeType, {
    required void Function(Duration position) onPosition,
    required void Function() onEnded,
  }) async {
    stop();
    final url = web.URL.createObjectURL(
      web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType)),
    );
    final audio = web.HTMLAudioElement()..src = url;
    _url = url;
    _audio = audio;
    audio.ontimeupdate = ((web.Event _) {
      if (_audio != audio) return;
      onPosition(Duration(milliseconds: (audio.currentTime * 1000).round()));
    }).toJS;
    audio.onended = ((web.Event _) {
      if (_audio != audio) return;
      stop();
      onEnded();
    }).toJS;
    await audio.play().toDart;
  }

  @override
  void pause() => _audio?.pause();

  @override
  Future<void> resume() async {
    await _audio?.play().toDart;
  }

  @override
  void stop() {
    _audio?.pause();
    _audio = null;
    if (_url case final url?) web.URL.revokeObjectURL(url);
    _url = null;
  }
}

/// [FileSaver] with a temporary `<a download>` link. The blob has a neutral
/// type, so an uploaded HTML or SVG file is saved, never opened on the
/// app's own origin.
class _WebFileSaver implements FileSaver {
  @override
  void save(Uint8List bytes, String fileName) {
    final url = web.URL.createObjectURL(
      web.Blob(
        [bytes.toJS].toJS,
        web.BlobPropertyBag(type: 'application/octet-stream'),
      ),
    );
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body?.append(link);
    link
      ..click()
      ..remove();
    // The browser reads the URL after the click returns.
    Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
  }
}
