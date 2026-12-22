import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/user.dart';

/// Avatar button with a popover: identity, role, sign out.
class UserMenu extends ConsumerStatefulWidget {
  const UserMenu({super.key});

  @override
  ConsumerState<UserMenu> createState() => _UserMenuState();
}

class _UserMenuState extends ConsumerState<UserMenu> {
  final _popover = ShadPopoverController();

  @override
  void dispose() {
    _popover.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    _popover.hide();
    final toaster = ref.read(toasterProvider);
    await ref.read(sessionControllerProvider.notifier).signOut();
    toaster.info('Signed out', description: 'See you soon.');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).value;
    if (user == null) return const SizedBox.shrink();

    return ShadPopover(
      controller: _popover,
      anchor: const ShadAnchorAuto(
        followerAnchor: Alignment.topRight,
        targetAnchor: Alignment.bottomRight,
        offset: Offset(0, 8),
      ),
      padding: EdgeInsets.zero,
      popover: (context) => SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  UserAvatar(user: user, size: 40),
                  Gap.md,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.small.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          user.email,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.muted.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(children: [RoleBadge(role: user.role)]),
            ),
            const ShadSeparator.horizontal(margin: EdgeInsets.zero),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
                0,
              ),
              child: ShadButton.ghost(
                width: double.infinity,
                mainAxisAlignment: MainAxisAlignment.start,
                leading: const Icon(LucideIcons.settings, size: 16),
                onPressed: () {
                  _popover.hide();
                  const SettingsRoute().go(context);
                },
                child: const Text('Settings'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: ShadButton.ghost(
                width: double.infinity,
                mainAxisAlignment: MainAxisAlignment.start,
                foregroundColor: context.colors.destructive,
                hoverForegroundColor: context.colors.destructive,
                leading: const Icon(LucideIcons.logOut, size: 16),
                onPressed: _signOut,
                child: const Text('Sign out'),
              ),
            ),
          ],
        ),
      ),
      child: ShadButton.ghost(
        padding: const EdgeInsets.all(2),
        width: 40,
        height: 40,
        onPressed: _popover.toggle,
        child: UserAvatar(user: user, size: 34),
      ),
    );
  }
}

/// The account's photo, or its initials on the brand gradient (also when
/// the photo can't be loaded).
class UserAvatar extends ConsumerWidget {
  const UserAvatar({super.key, required this.user, this.size = 36});

  final User user;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        shape: BoxShape.circle,
      ),
      child: Text(
        user.initials,
        style: TextStyle(
          color: const Color(0xFFFFFFFF),
          fontWeight: FontWeight.w600,
          fontSize: size * 0.38,
        ),
      ),
    );
    final photo = user.avatarUri(ref.watch(appEnvProvider).apiBaseUrl);
    if (photo == null) return initials;
    return ClipOval(
      child: Image.network(
        photo.toString(),
        key: ValueKey(photo),
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: user.name,
        errorBuilder: (_, _, _) => initials,
      ),
    );
  }
}

class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          role == UserRole.admin ? LucideIcons.shieldCheck : LucideIcons.user,
          size: 12,
        ),
        const SizedBox(width: 4),
        Text(role.label),
      ],
    );
    return role == UserRole.admin
        ? ShadBadge(child: label)
        : ShadBadge.secondary(child: label);
  }
}
