import 'package:flutter/widgets.dart';

/// Spacing tokens. Generous whitespace is the editorial signal.
abstract final class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double gutter = 20; // default page horizontal padding
}

abstract final class Radii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double pill = 999;
}

abstract final class Insets {
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: Spacing.gutter, vertical: Spacing.md);
  static const EdgeInsets pageHorizontal = EdgeInsets.symmetric(horizontal: Spacing.gutter);
}

abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 250);
}

/// Convenience gap widgets.
abstract final class Gap {
  static const Widget xs = SizedBox(height: Spacing.xs, width: Spacing.xs);
  static const Widget sm = SizedBox(height: Spacing.sm, width: Spacing.sm);
  static const Widget md = SizedBox(height: Spacing.md, width: Spacing.md);
  static const Widget lg = SizedBox(height: Spacing.lg, width: Spacing.lg);
  static const Widget xl = SizedBox(height: Spacing.xl, width: Spacing.xl);
  static const Widget xxl = SizedBox(height: Spacing.xxl, width: Spacing.xxl);
}
