import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/enums.dart';
import '../providers/closet_providers.dart';

/// Single-select category pills: all · top · bottom · dress · …
class ClosetFilterBar extends ConsumerWidget {
  const ClosetFilterBar({super.key});

  // Display label + the category it maps to (null = "all").
  static const _chips = <(String, Category?)>[
    ('all', null),
    ('top', Category.tops),
    ('bottom', Category.bottoms),
    ('dress', Category.dresses),
    ('outerwear', Category.outerwear),
    ('shoes', Category.shoes),
    ('accessory', Category.accessories),
    ('bag', Category.bags),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(closetFilterProvider).category;
    final notifier = ref.read(closetFilterProvider.notifier);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, cat) in _chips)
          _FilterPill(
            label: label,
            selected: selected == cat,
            onTap: () => notifier.selectCategory(cat),
          ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? DrapeColors.espresso : DrapeColors.linen,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: DrapeTypography.sans(
            size: 14,
            weight: FontWeight.w500,
            color: selected ? DrapeColors.onEspresso : DrapeColors.slate,
          ),
        ),
      ),
    );
  }
}
