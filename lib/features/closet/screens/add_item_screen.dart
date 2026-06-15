import 'package:flutter/material.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/vera_bubble.dart';

/// Add-item entry — camera/gallery are stubs in the design phase.
class AddItemScreen extends StatelessWidget {
  const AddItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add an item')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xl),
        children: [
          const VeraMessage(
            message:
                'Snap a clean photo on a plain background and I’ll detect the garment, colors, '
                'and how to tag it.',
          ),
          const SizedBox(height: Spacing.xl),
          Row(
            children: [
              Expanded(
                child: _SourceCard(
                  icon: Icons.photo_camera_outlined,
                  label: 'Camera',
                  onTap: () => context.showSnack('Camera capture lands with the backend.'),
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: _SourceCard(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: () => context.showSnack('Gallery import lands with the backend.'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          Text('The scan will extract', style: context.text.titleMedium),
          const SizedBox(height: Spacing.md),
          ...[
            'Category & subcategory',
            'Color, dominant & secondary',
            'Pattern, formality, material',
            'Brand guess',
            'Style, occasion & season tags',
          ].map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 16, color: DrapeColors.clay),
                  const SizedBox(width: Spacing.sm),
                  Text(line, style: context.text.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: DrapeColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: DrapeColors.ink),
            const SizedBox(height: Spacing.sm),
            Text(label, style: context.text.titleSmall),
          ],
        ),
      ),
    );
  }
}
