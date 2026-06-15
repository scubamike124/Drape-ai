import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// A read-only pill label (category, season, formality).
class DrapeChip extends StatelessWidget {
  const DrapeChip({super.key, required this.label, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? DrapeColors.clayWash : DrapeColors.linen,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent ? DrapeColors.clayWash : DrapeColors.line),
      ),
      child: Text(
        label,
        style: DrapeTypography.sans(
          size: 12,
          weight: FontWeight.w600,
          letterSpacing: 0.3,
          color: accent ? DrapeColors.clay : DrapeColors.slate,
        ),
      ),
    );
  }
}

/// A selectable filter pill.
class DrapeChoiceChip extends StatelessWidget {
  const DrapeChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? DrapeColors.clayWash : DrapeColors.paper,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? DrapeColors.clay : DrapeColors.line),
        ),
        child: Text(
          label,
          style: DrapeTypography.sans(
            size: 13,
            weight: FontWeight.w600,
            letterSpacing: 0.2,
            color: selected ? DrapeColors.clay : DrapeColors.slate,
          ),
        ),
      ),
    );
  }
}
