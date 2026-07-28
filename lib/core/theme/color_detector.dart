import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

/// A detected garment colour: its hex value and a human-readable name.
class DetectedColor {
  const DetectedColor(this.hex, this.name);

  final String hex;
  final String name;
}

/// Detects the dominant garment colour from image [bytes].
///
/// Accuracy comes from sampling only the **centre** of the photo — where the
/// garment usually sits — so the surrounding background (table, wall, hanger)
/// doesn't skew the result. The most populous colour in that region wins.
Future<DetectedColor> detectGarmentColor(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final iw = frame.image.width.toDouble();
    final ih = frame.image.height.toDouble();
    frame.image.dispose();
    if (iw <= 0 || ih <= 0) return const DetectedColor('#9E9E9E', 'Unknown');

    // Work on a small, aspect-correct copy for speed.
    const maxDim = 320.0;
    final scale = maxDim / (iw >= ih ? iw : ih);
    final size = Size(iw * scale, ih * scale);

    // Centre crop: 60% of width, 64% of height — skips the edges/background.
    final region = Rect.fromLTWH(
      size.width * 0.20,
      size.height * 0.18,
      size.width * 0.60,
      size.height * 0.64,
    );

    final palette = await PaletteGenerator.fromImageProvider(
      MemoryImage(bytes),
      size: size,
      region: region,
      maximumColorCount: 16,
    );

    final color = _dominantOf(palette);
    return DetectedColor(_toHex(color), namedColor(color));
  } catch (_) {
    return const DetectedColor('#9E9E9E', 'Unknown');
  }
}

/// The most representative garment colour: the swatch covering the most pixels
/// in the sampled region.
Color _dominantOf(PaletteGenerator p) {
  if (p.paletteColors.isNotEmpty) {
    final sorted = [...p.paletteColors]..sort((a, b) => b.population.compareTo(a.population));
    return sorted.first.color;
  }
  return p.dominantColor?.color ?? const Color(0xFF9E9E9E);
}

String _toHex(Color c) {
  String two(double v) => (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${two(c.r)}${two(c.g)}${two(c.b)}'.toUpperCase();
}

/// A curated wardrobe palette → the nearest name wins (perceptual distance).
const Map<String, int> _namedColors = {
  'White': 0xFFFFFF,
  'Ivory': 0xF2EFE9,
  'Cream': 0xF3E9D2,
  'Beige': 0xD8C5A6,
  'Tan': 0xC8A27C,
  'Camel': 0xC19A6B,
  'Brown': 0x6B4A2F,
  'Charcoal': 0x3A3A3A,
  'Gray': 0x9E9E9E,
  'Black': 0x1A1A1A,
  'Navy': 0x2C3A52,
  'Blue': 0x3F5C8A,
  'Light blue': 0xAEC6E0,
  'Teal': 0x2E6B6B,
  'Green': 0x4E7A51,
  'Olive': 0x6F7035,
  'Sage': 0x9CAF88,
  'Burgundy': 0x5C1A2B,
  'Red': 0xB0342B,
  'Pink': 0xE8A6B0,
  'Coral': 0xD86B4F,
  'Orange': 0xC9682C,
  'Mustard': 0xCBA135,
  'Yellow': 0xE6C84F,
  'Purple': 0x6B4E8A,
  'Lavender': 0xB6A8D6,
};

/// Nearest named colour using the "redmean" weighted-RGB distance, which tracks
/// human perception better than a plain Euclidean distance.
String namedColor(Color c) {
  final ar = c.r * 255, ag = c.g * 255, ab = c.b * 255;
  String best = 'Neutral';
  double bestDist = double.infinity;
  _namedColors.forEach((name, value) {
    final br = ((value >> 16) & 0xFF).toDouble();
    final bg = ((value >> 8) & 0xFF).toDouble();
    final bb = (value & 0xFF).toDouble();
    final rmean = (ar + br) / 2;
    final dr = ar - br, dg = ag - bg, db = ab - bb;
    final dist =
        (2 + rmean / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rmean) / 256) * db * db;
    if (dist < bestDist) {
      bestDist = dist;
      best = name;
    }
  });
  return best;
}
