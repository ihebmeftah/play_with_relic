import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/time_ago_text.dart';
import '../../../team/views/widgets/confirm_delete.dart';
import '../../controllers/settings_controllers.dart';
import '../../models/session.dart';

/// Devices the account is signed in on, with "sign out" per device and
/// for all others. Kept live by the realtime socket.
class SessionsSection extends ConsumerStatefulWidget {
  const SessionsSection({super.key});

  @override
  ConsumerState<SessionsSection> createState() => _SessionsSectionState();
}

class _SessionsSectionState extends ConsumerState<SessionsSection> {
  /// The session being signed out (`-1` = all others), for its spinner.
  int? _pending;

  Future<void> _revoke(Session session) async {
    final ok = await confirmDelete(
      context,
      title: 'Sign out this device?',
      message:
          '${session.device.label} will be signed out right away and has to '
          'sign in again.',
      confirmLabel: 'Sign out',
    );
    if (!ok || !mounted) return;
    await _run(
      session.id,
      () =>
          ref.read(sessionRevokeControllerProvider.notifier).revoke(session.id),
      success: '${session.device.label} signed out',
    );
  }

  Future<void> _revokeOthers(int count) async {
    final ok = await confirmDelete(
      context,
      title: 'Sign out all other devices?',
      message:
          '$count other ${count == 1 ? 'session' : 'sessions'} will be signed '
          'out. You stay signed in here.',
      confirmLabel: 'Sign out all',
    );
    if (!ok || !mounted) return;
    await _run(
      -1,
      () => ref.read(sessionRevokeControllerProvider.notifier).revokeOthers(),
      success: 'Other devices signed out',
    );
  }

  Future<void> _run(
    int key,
    Future<Object?> Function() action, {
    required String success,
  }) async {
    final toaster = ref.read(toasterProvider);
    setState(() => _pending = key);
    final error = await action();
    if (mounted) setState(() => _pending = null);
    if (error == null) {
      toaster.success(success);
    } else {
      toaster.apiError(error, title: "Couldn't sign out that session");
      // It may have ended meanwhile: show the server's view.
      ref.invalidate(sessionsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched so auto-dispose doesn't end it mid-call.
    ref.watch(sessionRevokeControllerProvider);
    final sessions = ref.watch(sessionsProvider);
    final others = sessions.value?.where((s) => !s.current).length ?? 0;

    return ShadCard(
      title: const Text('Where you are signed in'),
      description: const Text(
        'Sign out any device you don\'t recognize, or that you no longer use.',
      ),
      footer: others > 0
          ? Align(
              alignment: Alignment.centerRight,
              child: LoadingButton(
                label: context.screenSize == ScreenSize.compact
                    ? 'Sign out others'
                    : 'Sign out all other devices',
                loadingLabel: 'Signing out…',
                icon: LucideIcons.logOut,
                variant: LoadingButtonVariant.destructive,
                loading: _pending == -1,
                onPressed: _pending == null
                    ? () => _revokeOthers(others)
                    : null,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: switch (sessions) {
          AsyncData(:final value) when value.isEmpty => const EmptyState(
            icon: LucideIcons.monitorSmartphone,
            title: 'No active sessions',
          ),
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in value.indexed) ...[
                if (i > 0)
                  const ShadSeparator.horizontal(
                    margin: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  ),
                _SessionTile(
                  session: s,
                  pending: _pending == s.id,
                  onRevoke: s.current || _pending != null
                      ? null
                      : () => _revoke(s),
                ),
              ],
            ],
          ),
          AsyncError(:final error) => ErrorView.fromError(
            error,
            onRetry: () => ref.invalidate(sessionsProvider),
          ),
          _ => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: LoadingView(),
          ),
        },
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.pending,
    required this.onRevoke,
  });

  final Session session;
  final bool pending;
  final VoidCallback? onRevoke;

  static IconData _icon(DeviceType type) => switch (type) {
    DeviceType.mobile => LucideIcons.smartphone,
    DeviceType.tablet => LucideIcons.tablet,
    DeviceType.desktop => LucideIcons.monitor,
    DeviceType.unknown => LucideIcons.monitorSmartphone,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final muted = context.text.muted.copyWith(fontSize: 13);
    final where = [
      session.location ?? 'Unknown location',
      ?session.ipAddress,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: AppRadius.card,
            ),
            child: Icon(
              _icon(session.device.type),
              size: 20,
              color: colors.mutedForeground,
            ),
          ),
          Gap.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      session.device.label,
                      style: context.text.small.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (session.current)
                      const ShadBadge(child: Text('This device')),
                  ],
                ),
                const SizedBox(height: 2),
                Text(where, style: muted, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                if (session.online)
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Active now',
                          style: muted.copyWith(color: colors.success),
                        ),
                      ),
                    ],
                  )
                else
                  TimeAgoText(
                    session.lastActiveAt,
                    builder: (ago) => 'Last active $ago',
                    style: muted,
                  ),
                Text(
                  'Signed in ${formatDate(session.createdAt)}',
                  style: muted,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!session.current) ...[
            Gap.sm,
            LoadingButton(
              label: 'Sign out',
              loadingLabel: 'Signing out…',
              variant: LoadingButtonVariant.outline,
              size: ShadButtonSize.sm,
              loading: pending,
              onPressed: onRevoke,
            ),
          ],
        ],
      ),
    );
  }
}
