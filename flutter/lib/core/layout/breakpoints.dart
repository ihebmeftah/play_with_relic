import 'package:flutter/widgets.dart';

/// Layout breakpoints (logical pixels) for the web layout.
enum ScreenSize {
  /// < 720: phone / narrow window. Sidebar becomes a sheet.
  compact,

  /// 720–1199: tablet / small laptop. Sidebar shows icons only.
  medium,

  /// ≥ 1200: desktop. Full sidebar.
  expanded;

  static ScreenSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  static ScreenSize fromWidth(double width) => width < 720
      ? compact
      : width < 1200
      ? medium
      : expanded;
}

extension ScreenSizeContext on BuildContext {
  ScreenSize get screenSize => ScreenSize.of(this);
}
