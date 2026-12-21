import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_spinner.dart';

enum LoadingButtonVariant { primary, secondary, outline, destructive, ghost }

/// A [ShadButton] that shows a spinner and ignores taps while [loading].
///
/// Only this button is disabled during its own request: the rest of the
/// screen stays usable (no blocking overlays).
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.icon,
    this.variant = LoadingButtonVariant.primary,
    this.expand = false,
    this.size,
  });

  final String label;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final LoadingButtonVariant variant;
  final ShadButtonSize? size;

  /// Fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final leading = loading
        ? const AppSpinner(size: 14)
        : icon == null
        ? null
        : Icon(icon, size: 16);
    final child = Text(loading ? (loadingLabel ?? label) : label);
    final onTap = loading ? null : onPressed;
    final width = expand ? double.infinity : null;

    return switch (variant) {
      LoadingButtonVariant.primary => ShadButton(
        onPressed: onTap,
        leading: leading,
        width: width,
        size: size,
        child: child,
      ),
      LoadingButtonVariant.secondary => ShadButton.secondary(
        onPressed: onTap,
        leading: leading,
        width: width,
        size: size,
        child: child,
      ),
      LoadingButtonVariant.outline => ShadButton.outline(
        onPressed: onTap,
        leading: leading,
        width: width,
        size: size,
        child: child,
      ),
      LoadingButtonVariant.destructive => ShadButton.destructive(
        onPressed: onTap,
        leading: leading,
        width: width,
        size: size,
        child: child,
      ),
      LoadingButtonVariant.ghost => ShadButton.ghost(
        onPressed: onTap,
        leading: leading,
        width: width,
        size: size,
        child: child,
      ),
    };
  }
}
