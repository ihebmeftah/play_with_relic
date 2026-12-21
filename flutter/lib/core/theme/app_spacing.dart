import 'package:flutter/widgets.dart';

/// 4-pt spacing scale. Use these instead of magic numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class AppRadius {
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius control = BorderRadius.all(Radius.circular(md));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

/// Gap widgets, so layouts read as `Gap.md` rather than `SizedBox(...)`.
abstract final class Gap {
  static const xs = SizedBox.square(dimension: AppSpacing.xs);
  static const sm = SizedBox.square(dimension: AppSpacing.sm);
  static const md = SizedBox.square(dimension: AppSpacing.md);
  static const lg = SizedBox.square(dimension: AppSpacing.lg);
  static const xl = SizedBox.square(dimension: AppSpacing.xl);
  static const xxl = SizedBox.square(dimension: AppSpacing.xxl);
  static const xxxl = SizedBox.square(dimension: AppSpacing.xxxl);
}
