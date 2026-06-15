import 'package:flutter/material.dart';

import '../extensions/build_context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'vera_avatar.dart';

/// A message from Vera, the AI stylist — avatar + clayWash bubble.
class VeraMessage extends StatelessWidget {
  const VeraMessage({
    super.key,
    required this.message,
    this.showAvatar = true,
    this.label = 'Vera',
  });

  final String message;
  final bool showAvatar;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAvatar) ...[
          const VeraAvatar(size: 36),
          const SizedBox(width: Spacing.sm),
        ],
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: DrapeColors.clayWash,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(Radii.sm),
                topRight: Radius.circular(Radii.md),
                bottomLeft: Radius.circular(Radii.md),
                bottomRight: Radius.circular(Radii.md),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.labelSmall!.copyWith(color: DrapeColors.clay)),
                const SizedBox(height: Spacing.xs),
                Text(
                  message,
                  style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
