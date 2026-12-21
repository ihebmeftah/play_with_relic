import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../controllers/profile_refresh_controller.dart';
import 'user_menu.dart';

/// The signed-in user, from `GET /auth/me`, with a non-blocking refresh.
class ProfileCard extends ConsumerWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(profileRefreshControllerProvider, (prev, next) {
      final toaster = ref.read(toasterProvider);
      switch (next) {
        case AsyncError(:final error):
          toaster.apiError(
            error,
            title: "Couldn't refresh profile",
            onRetry: () =>
                ref.read(profileRefreshControllerProvider.notifier).refresh(),
          );
        case AsyncData() when prev is AsyncLoading:
          toaster.success('Profile up to date');
        default:
      }
    });

    final user = ref.watch(sessionControllerProvider).value;
    final refreshing = ref.watch(profileRefreshControllerProvider).isLoading;
    if (user == null) return const SizedBox.shrink();

    final joined = DateFormat.yMMMd().format(user.createdAt.toLocal());

    return ShadCard(
      title: Row(
        children: [
          const Expanded(child: Text('Your profile')),
          ShadTooltip(
            builder: (_) => const Text('Refresh from server'),
            child: ShadIconButton.ghost(
              width: 32,
              height: 32,
              iconSize: 16,
              icon: refreshing
                  ? const AppSpinner(size: 14)
                  : const Icon(LucideIcons.refreshCw),
              onPressed: refreshing
                  ? null
                  : () => ref
                        .read(profileRefreshControllerProvider.notifier)
                        .refresh(),
            ),
          ),
        ],
      ),
      description: const Text('Account details from your session.'),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                UserAvatar(user: user, size: 52),
                Gap.lg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: context.text.large,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.email,
                        style: context.text.muted,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Gap.lg,
            const ShadSeparator.horizontal(margin: EdgeInsets.zero),
            Gap.md,
            _InfoRow(
              icon: LucideIcons.shield,
              label: 'Role',
              value: RoleBadge(role: user.role),
            ),
            _InfoRow(
              icon: LucideIcons.calendar,
              label: 'Member since',
              value: Text(joined, style: context.text.small),
            ),
            _InfoRow(
              icon: LucideIcons.hash,
              label: 'User ID',
              value: Text('${user.id}', style: context.text.small),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.colors.mutedForeground),
          Gap.md,
          Expanded(child: Text(label, style: context.text.muted)),
          value,
        ],
      ),
    );
  }
}
