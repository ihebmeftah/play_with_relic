import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../network/api_exception.dart';
import '../theme/theme_extensions.dart';

/// Non-blocking notifications (shadcn Sonner: stacked, auto-dismissing).
///
/// Works without a [BuildContext], so controllers and app-level listeners
/// can report outcomes. It shows toasts over the root navigator, which sits
/// below the `ShadSonner` that `ShadApp` inserts.
///
/// Rule of thumb: errors never block the UI. Show a toast, keep the screen
/// interactive, and offer a retry where it makes sense.
class AppToaster {
  AppToaster(this._navigatorKey);

  final GlobalKey<NavigatorState> _navigatorKey;

  void success(String title, {String? description}) =>
      _show(_ToastKind.success, title, description: description);

  void info(String title, {String? description}) =>
      _show(_ToastKind.info, title, description: description);

  void warning(
    String title, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _show(
    _ToastKind.warning,
    title,
    description: description,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  void error(
    String title, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _show(
    _ToastKind.error,
    title,
    description: description,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Shows the user-facing message of any error. Pass [onRetry] to offer a
  /// retry button for transient failures.
  void apiError(Object error, {String? title, VoidCallback? onRetry}) {
    final e = ApiException.from(error);
    if (e.kind == ApiErrorKind.cancelled) return;
    this.error(
      title ?? _titleFor(e.kind),
      description: e.message,
      actionLabel: onRetry == null ? null : 'Retry',
      onAction: onRetry,
    );
  }

  static String _titleFor(ApiErrorKind kind) => switch (kind) {
    ApiErrorKind.network => 'Connection problem',
    ApiErrorKind.unauthorized => 'Not signed in',
    ApiErrorKind.forbidden => 'Access denied',
    ApiErrorKind.validation => 'Check the form',
    ApiErrorKind.conflict => 'Already exists',
    ApiErrorKind.server => 'Server error',
    _ => 'Something went wrong',
  };

  void _show(
    _ToastKind kind,
    String title, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    final sonner = ShadSonner.maybeOf(context);
    if (sonner == null) return;

    final colors = context.colors;
    final (icon, color) = switch (kind) {
      _ToastKind.success => (LucideIcons.circleCheck, colors.success),
      _ToastKind.info => (LucideIcons.info, colors.info),
      _ToastKind.warning => (LucideIcons.triangleAlert, colors.warning),
      _ToastKind.error => (LucideIcons.circleX, colors.destructive),
    };

    final id = UniqueKey();
    sonner.show(
      ShadToast(
        id: id,
        duration: kind == _ToastKind.error
            ? const Duration(seconds: 6)
            : const Duration(seconds: 4),
        title: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Flexible(child: Text(title)),
          ],
        ),
        description: description == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Text(description),
              ),
        action: (actionLabel == null || onAction == null)
            ? null
            : ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () {
                  sonner.hide(id);
                  onAction();
                },
                child: Text(actionLabel),
              ),
      ),
    );
  }
}

enum _ToastKind { success, info, warning, error }
