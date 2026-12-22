import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadColorScheme;

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/api_url.dart';
import '../../../../core/widgets/presence.dart';

/// Someone's profile photo ([avatarUrl], a path on the API), or their
/// initials in a circle when they have none or it can't be loaded. Admins
/// get the primary tint, online people a dot. Used by the inbox and the
/// team list.
class ContactAvatar extends ConsumerWidget {
  const ContactAvatar({
    super.key,
    required this.initials,
    this.avatarUrl,
    this.admin = false,
    this.online = false,
    this.size = 36,
  });

  final String initials;
  final String? avatarUrl;
  final bool admin;
  final bool online;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final fallback = _circle(context, colors);
    final photo = apiUrl(ref.watch(appEnvProvider).apiBaseUrl, avatarUrl);
    return OnlineBadge(
      online: online,
      child: photo == null
          ? fallback
          : ClipOval(
              child: Image.network(
                photo.toString(),
                key: ValueKey(photo),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }

  Widget _circle(BuildContext context, ShadColorScheme colors) {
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
