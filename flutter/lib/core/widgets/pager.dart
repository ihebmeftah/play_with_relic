import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../network/paged_response.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_extensions.dart';

/// Previous / "Page x of y" / Next. Icon-only buttons on phones.
class Pager extends StatelessWidget {
  const Pager({
    super.key,
    required this.meta,
    required this.compact,
    required this.onPage,
  });

  final PageMeta meta;
  final bool compact;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final previous = meta.hasPrevious ? () => onPage(meta.page - 1) : null;
    final next = meta.hasNext ? () => onPage(meta.page + 1) : null;
    const prevIcon = Icon(LucideIcons.chevronLeft, size: 16);
    const nextIcon = Icon(LucideIcons.chevronRight, size: 16);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          ShadIconButton.outline(
            icon: prevIcon,
            width: 32,
            height: 32,
            onPressed: previous,
          )
        else
          ShadButton.outline(
            size: ShadButtonSize.sm,
            leading: prevIcon,
            onPressed: previous,
            child: const Text('Previous'),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'Page ${meta.page} of ${meta.totalPages}',
            style: context.text.small,
          ),
        ),
        if (compact)
          ShadIconButton.outline(
            icon: nextIcon,
            width: 32,
            height: 32,
            onPressed: next,
          )
        else
          ShadButton.outline(
            size: ShadButtonSize.sm,
            trailing: nextIcon,
            onPressed: next,
            child: const Text('Next'),
          ),
      ],
    );
  }
}
