import 'package:flutter/widgets.dart';

import '../../../../core/theme/theme_extensions.dart';

/// Initials in a circle; admins get the primary tint.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.initials,
    this.admin = false,
    this.size = 36,
  });

  final String initials;
  final bool admin;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: admin
            ? colors.primary.withValues(alpha: 0.15)
            : colors.secondary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: context.text.small.copyWith(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: admin ? colors.primary : colors.secondaryForeground,
        ),
      ),
    );
  }
}

/// Small count pill (unread messages).
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: context.text.small.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colors.primaryForeground,
        ),
      ),
    );
  }
}
