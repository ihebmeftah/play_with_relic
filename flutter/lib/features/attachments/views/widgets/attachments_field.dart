import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../controllers/attachments_controllers.dart';
import '../../models/attachment.dart';
import 'attachment_tile.dart';
import 'voice_recorder_bar.dart';

/// Opens the file dialog and adds the chosen files to [draft], with a toast
/// for refused ones.
Future<void> pickAttachments(WidgetRef ref, AttachmentsDraft draft) async {
  final toaster = ref.read(toasterProvider);
  final List<DraftFile> files;
  try {
    files = await ref.read(attachmentPickerProvider).pick();
  } catch (_) {
    toaster.error("Can't read this file");
    return;
  }
  final problems = draft.addAll(files);
  if (problems.isNotEmpty) {
    toaster.error('Some files were not added', description: problems.first);
  }
}

/// Form section: the [saved] attachments and the [draft]'s new ones, with
/// buttons to attach files and, with [allowVoice], record. [readOnly] only
/// lists them.
class AttachmentsField extends ConsumerWidget {
  const AttachmentsField({
    super.key,
    required this.draft,
    this.saved = const [],
    this.allowVoice = false,
    this.enabled = true,
    this.readOnly = false,
  });

  final AttachmentsDraft draft;
  final List<Attachment> saved;
  final bool allowVoice;

  /// `false` while the form is being saved.
  final bool enabled;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final kept = [
        for (final a in saved)
          if (!draft.removed.contains(a.id)) a,
      ];
      if (readOnly && kept.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            allowVoice ? 'Files and voice notes' : 'Files',
            style: context.text.small.copyWith(fontWeight: FontWeight.w500),
          ),
          for (final a in kept) ...[
            Gap.sm,
            AttachmentTile(
              key: ValueKey('attachment-${a.id}'),
              attachment: a,
              onRemove: readOnly || !enabled ? null : () => draft.remove(a),
            ),
          ],
          for (final f in draft.files) ...[
            Gap.sm,
            DraftFileTile(
              key: ObjectKey(f),
              file: f,
              onRemove: enabled ? () => draft.discard(f) : null,
            ),
          ],
          if (!readOnly) ...[
            Gap.sm,
            if (draft.recording)
              VoiceRecorderBar(draft: draft)
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ShadButton.outline(
                    key: const ValueKey('attach-files'),
                    size: ShadButtonSize.sm,
                    leading: const Icon(LucideIcons.paperclip, size: 16),
                    onPressed: enabled
                        ? () => pickAttachments(ref, draft)
                        : null,
                    child: const Text('Attach files'),
                  ),
                  if (allowVoice)
                    ShadButton.outline(
                      key: const ValueKey('record-voice'),
                      size: ShadButtonSize.sm,
                      leading: const Icon(LucideIcons.mic, size: 16),
                      onPressed: enabled ? () => draft.recording = true : null,
                      child: const Text('Record voice'),
                    ),
                ],
              ),
          ],
        ],
      );
    },
  );
}
