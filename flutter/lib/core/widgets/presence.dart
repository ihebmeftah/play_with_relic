import 'package:flutter/widgets.dart';

import '../theme/theme_extensions.dart';
import 'time_ago_text.dart';

/// Puts a green "online" dot on the bottom-right of [child] (an avatar).
class OnlineBadge extends StatelessWidget {
  const OnlineBadge({
    super.key,
    required this.online,
    required this.child,
    this.size = 10,
  });

  final bool online;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!online) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -1,
          bottom: -1,
          child: Semantics(
            label: 'Online',
            child: Container(
              key: const ValueKey('online-dot'),
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: context.colors.success,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.background, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Online", "Last seen 5 min ago", "Never signed in", "Deactivated".
/// [lastSeenAt] `null` with [tracksLastSeen] false (admins) = "Offline".
class PresenceText extends StatelessWidget {
  const PresenceText({
    super.key,
    required this.online,
    this.lastSeenAt,
    this.active = true,
    this.tracksLastSeen = true,
    this.style,
  });

  final bool online;
  final DateTime? lastSeenAt;
  final bool active;
  final bool tracksLastSeen;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.text.muted.copyWith(fontSize: 12);
    if (!active) {
      return Text(
        'Deactivated',
        style: base.copyWith(color: context.colors.destructive),
      );
    }
    if (online) {
      return Text(
        'Online',
        style: base.copyWith(color: context.colors.success),
      );
    }
    final at = lastSeenAt;
    if (at != null) {
      return TimeAgoText(at, builder: (ago) => 'Last seen $ago', style: base);
    }
    return Text(
      tracksLastSeen ? 'Never signed in' : 'Offline',
      style: base,
      overflow: TextOverflow.ellipsis,
    );
  }
}
