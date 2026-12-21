import 'package:flutter/widgets.dart';

/// Brand and semantic colors that shadcn's color scheme has no slot for.
/// Base UI colors (background, primary, border, ...) come from
/// `ShadTheme.of(context).colorScheme`; read semantic ones via
/// `context.colors` (see `theme_extensions.dart`).
abstract final class AppColors {
  // Brand: indigo → violet.
  static const brand = Color(0xFF6366F1);
  static const brandDeep = Color(0xFF4F46E5);
  static const brandAccent = Color(0xFF8B5CF6);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFA855F7)],
  );

  // Semantic (light / dark).
  static const successLight = Color(0xFF16A34A);
  static const successDark = Color(0xFF4ADE80);
  static const warningLight = Color(0xFFD97706);
  static const warningDark = Color(0xFFFBBF24);
  static const infoLight = Color(0xFF2563EB);
  static const infoDark = Color(0xFF60A5FA);

  /// Custom-slot keys on `ShadColorScheme.custom`.
  static const successKey = 'success';
  static const warningKey = 'warning';
  static const infoKey = 'info';
}
