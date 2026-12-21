import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/app_colors.dart';
import '../theme/theme_extensions.dart';

/// Brand mark (gradient tile) with an optional wordmark.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 32,
    this.showName = true,
    this.name = 'Taskflow',
    this.onDark = false,
  });

  final double size;
  final bool showName;
  final String name;

  /// Use a light wordmark (for gradient backgrounds).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: onDark ? Border.all(color: const Color(0x40FFFFFF)) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x406366F1),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        LucideIcons.listChecks,
        size: size * 0.56,
        color: const Color(0xFFFFFFFF),
      ),
    );
    if (!showName) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.35),
        Text(
          name,
          style: context.text.large.copyWith(
            fontSize: size * 0.56,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: onDark ? const Color(0xFFFFFFFF) : null,
          ),
        ),
      ],
    );
  }
}
