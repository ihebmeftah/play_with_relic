import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../controllers/attachments_controllers.dart';
import '../../models/attachment.dart';

/// A saved attachment: a file to download, or a voice clip to play.
/// [onRemove] adds a remove button; [color] is the foreground (on a
/// colored message bubble).
class AttachmentTile extends ConsumerWidget {
  const AttachmentTile({
    super.key,
    required this.attachment,
    this.onRemove,
    this.color,
  });

  final Attachment attachment;
  final VoidCallback? onRemove;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = attachment;
    if (a.isVoice) {
      return VoiceClip(
        id: a.id,
        mimeType: a.contentType,
        duration: a.duration,
        load: () => ref.read(attachmentsRepositoryProvider).download(a),
        onRemove: onRemove,
        color: color,
      );
    }
    final busy = ref.watch(attachmentDownloadsProvider).contains(a.id);
    return _FileRow(
      name: a.fileName,
      size: a.size,
      color: color,
      onRemove: onRemove,
      trailing: _TileButton(
        key: ValueKey('download-${a.id}'),
        icon: LucideIcons.download,
        label: 'Download ${a.fileName}',
        color: color,
        busy: busy,
        onPressed: () async {
          final toaster = ref.read(toasterProvider);
          final error = await ref
              .read(attachmentDownloadsProvider.notifier)
              .save(a);
          if (error != null) {
            toaster.apiError(error, title: 'Download failed');
          }
        },
      ),
    );
  }
}

/// A file or recording not saved yet; recordings can be played back.
class DraftFileTile extends StatelessWidget {
  const DraftFileTile({super.key, required this.file, required this.onRemove});

  final DraftFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => file.isVoice
      ? VoiceClip(
          id: file,
          mimeType: file.contentType,
          duration: file.duration,
          load: () async => file.bytes,
          onRemove: onRemove,
        )
      : _FileRow(name: file.name, size: file.size, onRemove: onRemove);
}

/// Play/pause, progress and time of one recording.
class VoiceClip extends ConsumerWidget {
  const VoiceClip({
    super.key,
    required this.id,
    required this.mimeType,
    required this.load,
    this.duration,
    this.onRemove,
    this.color,
  });

  /// Identifies the clip among all (attachment id, or the draft itself).
  final Object id;
  final String mimeType;
  final Future<Uint8List> Function() load;
  final Duration? duration;
  final VoidCallback? onRemove;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(clipPlaybackProvider);
    final mine = playback.id == id;
    final playing = mine && playback.playing;
    final position = mine ? playback.position : Duration.zero;
    final total = duration ?? Duration.zero;
    final fg = color ?? context.colors.foreground;

    return _Frame(
      color: color,
      child: Row(
        children: [
          _TileButton(
            key: ValueKey('play-${id is int ? id : 'draft'}'),
            icon: playing ? LucideIcons.pause : LucideIcons.play,
            label: playing ? 'Pause' : 'Play voice message',
            color: color,
            busy: mine && playback.loading,
            onPressed: () async {
              final toaster = ref.read(toasterProvider);
              final error = await ref
                  .read(clipPlaybackProvider.notifier)
                  .toggle(id, mimeType, load);
              if (error != null) {
                toaster.apiError(error, title: "Can't play this recording");
              }
            },
          ),
          Gap.sm,
          Expanded(
            child: ShadProgress(
              value: total == Duration.zero
                  ? 0
                  : (position.inMilliseconds / total.inMilliseconds).clamp(
                      0.0,
                      1.0,
                    ),
              minHeight: 4,
              color: fg,
              backgroundColor: fg.withValues(alpha: 0.25),
            ),
          ),
          Gap.sm,
          Text(
            formatClock(mine ? position : total),
            style: context.text.small.copyWith(fontSize: 12, color: fg),
          ),
          if (onRemove != null) _RemoveButton(onPressed: onRemove!),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.size,
    this.trailing,
    this.onRemove,
    this.color,
  });

  final String name;
  final int size;
  final Widget? trailing;
  final VoidCallback? onRemove;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.colors.foreground;
    return _Frame(
      color: color,
      child: Row(
        children: [
          Icon(LucideIcons.paperclip, size: 16, color: fg),
          Gap.sm,
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: context.text.small.copyWith(color: fg),
            ),
          ),
          Gap.sm,
          Text(
            formatBytes(size),
            style: context.text.small.copyWith(
              fontSize: 12,
              color:
                  color?.withValues(alpha: 0.75) ??
                  context.colors.mutedForeground,
            ),
          ),
          ?trailing,
          if (onRemove != null) _RemoveButton(onPressed: onRemove!),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 40, maxWidth: 360),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: BoxDecoration(
      border: Border.all(
        color: color?.withValues(alpha: 0.3) ?? context.colors.border,
      ),
      borderRadius: AppRadius.control,
    ),
    child: child,
  );
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) =>
      _TileButton(icon: LucideIcons.x, label: 'Remove', onPressed: onPressed);
}

class _TileButton extends StatelessWidget {
  const _TileButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool busy;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    child: ShadIconButton.ghost(
      width: 32,
      height: 32,
      padding: EdgeInsets.zero,
      foregroundColor: color,
      icon: busy ? AppSpinner(size: 14, color: color) : Icon(icon, size: 16),
      onPressed: busy ? null : onPressed,
    ),
  );
}
