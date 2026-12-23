import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/media/media.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../controllers/attachments_controllers.dart';
import '../../models/attachment.dart';

/// Records as soon as it is shown: elapsed time, cancel, done. The
/// recording is added to [draft]; `draft.recording` turns false when it
/// ends either way (the parent then hides this bar).
class VoiceRecorderBar extends ConsumerStatefulWidget {
  const VoiceRecorderBar({super.key, required this.draft});

  final AttachmentsDraft draft;

  /// Recording stops (and is kept) at this length.
  static const maxDuration = Duration(minutes: 5);

  @override
  ConsumerState<VoiceRecorderBar> createState() => _VoiceRecorderBarState();
}

class _VoiceRecorderBarState extends ConsumerState<VoiceRecorderBar> {
  late final VoiceRecorder _recorder;
  Timer? _ticker;
  var _seconds = 0;
  var _started = false;
  var _finishing = false;

  @override
  void initState() {
    super.initState();
    _recorder = ref.read(voiceRecorderProvider);
    unawaited(_start());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final toaster = ref.read(toasterProvider);
    try {
      await _recorder.start();
    } on VoiceRecorderException catch (e) {
      if (!mounted) return;
      toaster.error("Can't record", description: e.message);
      widget.draft.recording = false;
      return;
    }
    if (!mounted) return;
    setState(() => _started = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
      if (_seconds >= VoiceRecorderBar.maxDuration.inSeconds) {
        unawaited(_finish());
      }
    });
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    _ticker?.cancel();
    final toaster = ref.read(toasterProvider);
    final recording = await _recorder.stop();
    if (!mounted) return;
    final problems = recording == null
        ? ['Nothing was recorded.']
        : widget.draft.addAll([DraftFile.voice(recording)]);
    if (problems.isNotEmpty) {
      toaster.error('Recording not added', description: problems.first);
    }
    widget.draft.recording = false;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _started
                ? context.colors.destructive
                : context.colors.mutedForeground,
            shape: BoxShape.circle,
          ),
        ),
        Gap.sm,
        Expanded(
          child: Text(
            _started
                ? 'Recording ${formatClock(Duration(seconds: _seconds))}'
                : 'Waiting for the microphone…',
            overflow: TextOverflow.ellipsis,
            style: context.text.small,
          ),
        ),
        ShadButton.ghost(
          key: const ValueKey('cancel-recording'),
          size: ShadButtonSize.sm,
          onPressed: _finishing ? null : () => widget.draft.recording = false,
          child: const Text('Cancel'),
        ),
        ShadButton.secondary(
          key: const ValueKey('finish-recording'),
          size: ShadButtonSize.sm,
          leading: const Icon(LucideIcons.check, size: 16),
          onPressed: _started && !_finishing ? _finish : null,
          child: const Text('Done'),
        ),
      ],
    );
  }
}
