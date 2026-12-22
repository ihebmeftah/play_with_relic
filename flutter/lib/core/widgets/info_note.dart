import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_extensions.dart';

/// A one-line muted hint with an info icon (e.g. "Showing tasks assigned
/// to you" for a member who can't see them all).
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(LucideIcons.info, size: 14, color: context.colors.mutedForeground),
        Gap.xs,
        Expanded(child: Text(text, style: context.text.muted)),
      ],
    );
  }
}
