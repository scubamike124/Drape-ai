import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Editorial serif display (Playfair Display) for headings + sans (Inter) for
/// body/UI — matched to the Drape marketing site.
abstract final class DrapeTypography {
  /// A serif heading style (Playfair Display). High contrast, tight tracking.
  static TextStyle serif({
    required double size,
    FontWeight weight = FontWeight.w500,
    double height = 1.08,
    double letterSpacing = -0.3,
    Color color = DrapeColors.ink,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontStyle: fontStyle,
    );
  }

  /// Italic serif — the coral accent treatment (e.g. "Build your digital closet").
  static TextStyle serifItalic({
    required double size,
    FontWeight weight = FontWeight.w500,
    double height = 1.08,
    Color color = DrapeColors.clay,
  }) {
    return serif(
      size: size,
      weight: weight,
      height: height,
      color: color,
      fontStyle: FontStyle.italic,
    );
  }

  static TextStyle sans({
    required double size,
    FontWeight weight = FontWeight.w400,
    double height = 1.45,
    double letterSpacing = 0,
    Color color = DrapeColors.ink,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Small uppercase coral eyebrow label ("YOUR CLOSET, ORGANIZED").
  static TextStyle eyebrow({Color color = DrapeColors.clay}) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.6,
      color: color,
    );
  }

  static TextTheme textTheme() {
    return TextTheme(
      // Serif display / headings
      displayLarge: serif(size: 46, weight: FontWeight.w600, height: 1.02),
      displayMedium: serif(size: 38, weight: FontWeight.w600, height: 1.03),
      displaySmall: serif(size: 30, weight: FontWeight.w600),
      headlineMedium: serif(size: 26, weight: FontWeight.w600),
      headlineSmall: serif(size: 22, weight: FontWeight.w600),
      titleLarge: serif(size: 20, weight: FontWeight.w600, letterSpacing: -0.2),
      // Sans body / UI
      titleMedium: sans(size: 16, weight: FontWeight.w600, color: DrapeColors.ink),
      titleSmall: sans(size: 14, weight: FontWeight.w600, color: DrapeColors.slate),
      bodyLarge: sans(size: 16, color: DrapeColors.slate),
      bodyMedium: sans(size: 14, color: DrapeColors.slate),
      bodySmall: sans(size: 12, color: DrapeColors.mist, height: 1.4),
      labelLarge: sans(size: 14, weight: FontWeight.w600, letterSpacing: 0.2),
      labelMedium: sans(size: 12, weight: FontWeight.w600, letterSpacing: 0.4),
      // Eyebrow / small-caps caption used on cards + section labels.
      labelSmall: sans(size: 11, weight: FontWeight.w600, letterSpacing: 1.4, color: DrapeColors.mist),
    );
  }
}
