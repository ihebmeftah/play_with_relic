import 'media.dart';

// Outside a browser (unit and widget tests): tests override the providers.

VoiceRecorder createVoiceRecorder() => throw _unsupported;
ClipPlayer createClipPlayer() => throw _unsupported;
FileSaver createFileSaver() => throw _unsupported;

final _unsupported = UnsupportedError('Media needs a browser');
