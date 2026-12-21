import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_controller.g.dart';

/// Light/dark/system. Follows the OS until the user picks one.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;

  /// Flips between light and dark, resolving `system` with [isDarkNow].
  void toggle({required bool isDarkNow}) =>
      state = isDarkNow ? ThemeMode.light : ThemeMode.dark;
}
