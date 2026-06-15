import 'package:flutter/material.dart';

import '../extensions/build_context_x.dart';
import '../theme/app_spacing.dart';
import 'vera_avatar.dart';

/// Centered empty state with Vera's voice + a primary CTA.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.ctaLabel,
    this.onCta,
    this.showVera = true,
  });

  final String title;
  final String message;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final bool showVera;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showVera) ...[
              const VeraAvatar(size: 56),
              const SizedBox(height: Spacing.lg),
            ],
            Text(title, style: context.text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.sm),
            Text(message, style: context.text.bodyMedium, textAlign: TextAlign.center),
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: Spacing.xl),
              FilledButton(onPressed: onCta, child: Text(ctaLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
