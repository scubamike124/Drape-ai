import 'package:flutter/material.dart';

/// Drape palette, matched to the marketing site: warm cream paper, espresso
/// dark sections, and a single coral accent. Photos are the hero.
abstract final class DrapeColors {
  // Text / ink (warm near-black)
  static const Color ink = Color(0xFF221A15); // primary text, serif headings
  static const Color slate = Color(0xFF6F665C); // secondary / body text
  static const Color mist = Color(0xFFA39A8C); // tertiary / captions / disabled

  // Surfaces
  static const Color paper = Color(0xFFFAF3E8); // scaffold background (warm cream)
  static const Color linen = Color(0xFFF3EBDC); // cards / chip backgrounds
  static const Color line = Color(0xFFE7DDCC); // hairline dividers / borders

  // Dark section (the "How it works" espresso band)
  static const Color espresso = Color(0xFF241712);
  static const Color onEspresso = Color(0xFFF3EBDC); // cream text on espresso

  // Accent (coral)
  static const Color clay = Color(0xFFD86B4F); // CTAs, active nav, links, Vera, eyebrow labels
  static const Color clayWash = Color(0xFFF6E3DB); // accent-tinted backgrounds

  // Status (muted, warm)
  static const Color success = Color(0xFF6E8B6E);
  static const Color error = Color(0xFFB04A3A);

  static const Color white = Color(0xFFFFFFFF);
}
