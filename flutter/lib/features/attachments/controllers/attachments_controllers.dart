import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../../core/media/media.dart';
import '../data/attachment_picker.dart';
import '../data/attachments_repository.dart';
import '../models/attachment.dart';

part 'attachments_controllers.g.dart';

@Riverpod(keepAlive: true)
AttachmentsRepository attachmentsRepository(Ref ref) =>
    getIt<AttachmentsRepository>();

@Riverpod(keepAlive: true)
AttachmentPicker attachmentPicker(Ref ref) => getIt<AttachmentPicker>();

@Riverpod(keepAlive: true)
VoiceRecorder voiceRecorder(Ref ref) => getIt<VoiceRecorder>();

@Riverpod(keepAlive: true)
ClipPlayer clipPlayer(Ref ref) => getIt<ClipPlayer>();

@Riverpod(keepAlive: true)
FileSaver fileSaver(Ref ref) => getIt<FileSaver>();

/// Pending file changes of one form or message composer. Nothing is sent
/// until it is saved.
class AttachmentsDraft extends ChangeNotifier {
  final _files = <DraftFile>[];
  final _removed = <int>{};
  var _recording = false;

  /// New files, in the order they were added.
  List<DraftFile> get files => List.unmodifiable(_files);

  /// Ids of already saved attachments to delete.
  Set<int> get removed => Set.unmodifiable(_removed);

  /// Whether a voice recording is in progress (saving now would lose it).
  bool get recording => _recording;
  set recording(bool value) {
    if (_recording == value) return;
    _recording = value;
    notifyListeners();
  }

  /// Adds the acceptable ones of [files]; returns what is wrong with the
  /// others.
  List<String> addAll(Iterable<DraftFile> files) {
    final problems = <String>[];
    for (final f in files) {
      final problem = _files.length >= DraftFile.maxCount
          ? '${f.name}: at most ${DraftFile.maxCount} files at once.'
          : f.problem;
      problem == null ? _files.add(f) : problems.add(problem);
    }
    notifyListeners();
    return problems;
  }

  void discard(DraftFile file) {
    _files.remove(file);
    notifyListeners();
  }

  void remove(Attachment attachment) {
    _removed.add(attachment.id);
    notifyListeners();
  }

  /// After a message was sent.
  void clear() {
    _files.clear();
    _removed.clear();
    notifyListeners();
  }
}

/// The clip being played, if any.
class ClipState {
  const ClipState({
    this.id,
    this.loading = false,
    this.playing = false,
    this.position = Duration.zero,
  });

  /// Which clip (see [ClipPlayback.toggle]); `null` = none.
  final Object? id;
  final bool loading;
  final bool playing;
  final Duration position;

  ClipState copyWith({bool? loading, bool? playing, Duration? position}) =>
      ClipState(
        id: id,
        loading: loading ?? this.loading,
        playing: playing ?? this.playing,
        position: position ?? this.position,
      );
}

/// Plays voice clips, one at a time across the app. Stops when no clip is
/// on screen any more.
@riverpod
class ClipPlayback extends _$ClipPlayback {
  var _run = 0;

  @override
  ClipState build() {
    final player = ref.watch(clipPlayerProvider);
    ref.onDispose(player.stop);
    return const ClipState();
  }

  /// Play / pause clip [id]. [load] gets its bytes when it starts. Returns
  /// `null`, or the error to toast.
  Future<Object?> toggle(
    Object id,
    String mimeType,
    Future<Uint8List> Function() load,
  ) async {
    final player = ref.read(clipPlayerProvider);
    if (state.id == id) {
      if (state.loading) return null;
      if (state.playing) {
        player.pause();
        state = state.copyWith(playing: false);
        return null;
      }
      state = state.copyWith(playing: true);
      await player.resume();
      return null;
    }
    final run = ++_run;
    bool current() => ref.mounted && run == _run;
    player.stop();
    state = ClipState(id: id, loading: true);
    try {
      final bytes = await load();
      if (!current()) return null;
      await player.play(
        bytes,
        mimeType,
        onPosition: (p) {
          if (current()) state = state.copyWith(position: p);
        },
        onEnded: () {
          if (current()) state = const ClipState();
        },
      );
      if (current()) state = state.copyWith(loading: false, playing: true);
      return null;
    } catch (e) {
      if (current()) state = const ClipState();
      return e;
    }
  }
}

/// Downloads attachments to the user's device; state = ids in progress.
@Riverpod(keepAlive: true)
class AttachmentDownloads extends _$AttachmentDownloads {
  @override
  Set<int> build() => const {};

  /// Returns `null` on success, or the error to toast.
  Future<Object?> save(Attachment attachment) async {
    if (state.contains(attachment.id)) return null;
    state = {...state, attachment.id};
    try {
      final bytes = await ref
          .read(attachmentsRepositoryProvider)
          .download(attachment);
      ref.read(fileSaverProvider).save(bytes, attachment.fileName);
      return null;
    } catch (e) {
      return e;
    } finally {
      state = {...state}..remove(attachment.id);
    }
  }
}
