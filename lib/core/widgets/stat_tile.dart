import 'package:flutter/material.dart';

import '../extensions/build_context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A big serif number above a small sans caption (DNA / Recap).
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, this.bordered = true});

  final String value;
  final String label;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: bordered
          ? BoxDecoration(
              color: DrapeColors.linen,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: DrapeColors.line),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: context.text.displaySmall),
          const SizedBox(height: Spacing.xs),
          Text(label.toUpperCase(), style: context.text.labelSmall),
        ],
      ),
    );
  }
}
