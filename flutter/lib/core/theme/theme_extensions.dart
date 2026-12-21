import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_colors.dart';

/// Shortcuts: `context.theme`, `context.colors`, `context.text`.
extension ThemeContext on BuildContext {
  ShadThemeData get theme => ShadTheme.of(this);
  ShadColorScheme get colors => ShadTheme.of(this).colorScheme;
  ShadTextTheme get text => ShadTheme.of(this).textTheme;
  bool get isDark => ShadTheme.of(this).brightness == Brightness.dark;
}

/// Semantic colors stored in [ShadColorScheme.custom] by `AppTheme`.
extension SemanticColors on ShadColorScheme {
  Color get success => custom[AppColors.successKey] ?? AppColors.successLight;
  Color get warning => custom[AppColors.warningKey] ?? AppColors.warningLight;
  Color get info => custom[AppColors.infoKey] ?? AppColors.infoLight;
}
