import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Vera's avatar — a clay monogram, drawn in-widget (no asset).
class VeraAvatar extends StatelessWidget {
  const VeraAvatar({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: DrapeColors.clayWash,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        'V',
        style: DrapeTypography.serif(
          size: size * 0.5,
          weight: FontWeight.w500,
          color: DrapeColors.clay,
          height: 1,
        ),
      ),
    );
  }
}
