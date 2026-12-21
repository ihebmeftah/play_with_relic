import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../network/api_exception.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_extensions.dart';
import 'app_spinner.dart';

/// Inline error state for a screen region, with an optional retry.
/// Prefer this over dialogs: the user can still navigate elsewhere.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.title,
    this.message,
    this.icon = LucideIcons.circleAlert,
    this.onRetry,
    this.secondaryAction,
  });

  /// Builds the copy from any error (usually an [ApiException]).
  factory ErrorView.fromError(
    Object error, {
    Key? key,
    VoidCallback? onRetry,
    Widget? secondaryAction,
  }) {
    final e = ApiException.from(error);
    return ErrorView(
      key: key,
      title: e.isNetwork ? "Can't connect" : 'Something went wrong',
      message: e.message,
      icon: e.isNetwork ? LucideIcons.wifiOff : LucideIcons.circleAlert,
      onRetry: onRetry,
      secondaryAction: secondaryAction,
    );
  }

  final String title;
  final String? message;
  final IconData icon;
  final VoidCallback? onRetry;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      iconColor: context.colors.destructive,
      title: title,
      message: message,
      actions: [
        if (onRetry != null)
          ShadButton(
            onPressed: onRetry,
            leading: const Icon(LucideIcons.rotateCw, size: 16),
            child: const Text('Try again'),
          ),
        ?secondaryAction,
      ],
    );
  }
}

/// Friendly empty state with an optional call to action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = LucideIcons.inbox,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => _StateLayout(
    icon: icon,
    iconColor: context.colors.primary,
    title: title,
    message: message,
    actions: [?action],
  );
}

/// Centered loading indicator with an optional caption.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSpinner(size: 24, color: context.colors.primary),
          if (message != null) ...[
            Gap.md,
            Text(message!, style: context.text.muted),
          ],
        ],
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: AppRadius.card,
                ),
                child: Icon(icon, size: 26, color: iconColor),
              ),
              Gap.lg,
              Text(title, style: context.text.h4, textAlign: TextAlign.center),
              if (message != null) ...[
                Gap.sm,
                Text(
                  message!,
                  style: context.text.muted,
                  textAlign: TextAlign.center,
                ),
              ],
              if (actions.isNotEmpty) ...[
                Gap.xl,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
