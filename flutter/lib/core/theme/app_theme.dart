import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Light and dark [ShadThemeData]. Built on shadcn's Zinc neutrals with an
/// indigo primary, so surfaces stay calm and actions stand out.
abstract final class AppTheme {
  static ShadThemeData get light => _build(
    brightness: Brightness.light,
    colorScheme: const ShadZincColorScheme.light(
      primary: AppColors.brandDeep,
      primaryForeground: Color(0xFFFFFFFF),
      ring: AppColors.brand,
      background: Color(0xFFFAFAFB),
      selection: Color(0x336366F1),
      custom: {
        AppColors.successKey: AppColors.successLight,
        AppColors.warningKey: AppColors.warningLight,
        AppColors.infoKey: AppColors.infoLight,
      },
    ),
  );

  static ShadThemeData get dark => _build(
    brightness: Brightness.dark,
    colorScheme: const ShadZincColorScheme.dark(
      primary: AppColors.brand,
      primaryForeground: Color(0xFFFFFFFF),
      ring: AppColors.brandAccent,
      background: Color(0xFF0B0B0F),
      card: Color(0xFF111116),
      popover: Color(0xFF111116),
      selection: Color(0x556366F1),
      custom: {
        AppColors.successKey: AppColors.successDark,
        AppColors.warningKey: AppColors.warningDark,
        AppColors.infoKey: AppColors.infoDark,
      },
    ),
  );

  static ShadThemeData _build({
    required Brightness brightness,
    required ShadColorScheme colorScheme,
  }) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      radius: AppRadius.control,
      cardTheme: ShadCardTheme(
        radius: AppRadius.card,
        padding: const EdgeInsets.all(AppSpacing.xl),
        shadows: brightness == Brightness.light
            ? const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : const [],
      ),
    );
  }
}
