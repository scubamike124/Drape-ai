import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/drape_chip.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/item.dart';
import '../providers/closet_providers.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(itemByIdProvider(itemId));

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.showSnack('Editing comes with the backend.'),
          ),
          const SizedBox(width: Spacing.sm),
        ],
      ),
      body: AsyncValueView(
        value: itemAsync,
        data: (item) => item == null
            ? const Center(child: Text('Item not found'))
            : _ItemDetailBody(item: item),
      ),
    );
  }
}

class _ItemDetailBody extends StatelessWidget {
  const _ItemDetailBody({required this.item});

  final ClothingItem item;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xxl),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.lg),
          child: NetworkPhoto(url: item.imageUrl, aspectRatio: 3 / 4),
        ),
        const SizedBox(height: Spacing.lg),
        if (item.brand != null) Text(item.brand!.toUpperCase(), style: context.text.labelSmall),
        const SizedBox(height: Spacing.xs),
        Text(item.name, style: context.text.displaySmall),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            DrapeChip(label: item.category.label),
            DrapeChip(label: item.formality.label),
            DrapeChip(label: item.pattern.label),
            for (final s in item.seasons) DrapeChip(label: s.label),
          ],
        ),
        const SizedBox(height: Spacing.xl),
        _DetailRow(label: 'Color', value: item.color),
        if (item.material != null) _DetailRow(label: 'Material', value: item.material!),
        if (item.subcategory != null) _DetailRow(label: 'Type', value: item.subcategory!),
        _DetailRow(label: 'Worn', value: '${item.wornCount} times'),
        if (item.cost != null) _DetailRow(label: 'Cost', value: '\$${item.cost!.toStringAsFixed(0)}'),
        if (item.costPerWear != null)
          _DetailRow(label: 'Cost / wear', value: '\$${item.costPerWear!.toStringAsFixed(2)}'),
        if (item.styleTags.isNotEmpty) _DetailRow(label: 'Style', value: item.styleTags.join(', ')),
        if (item.occasionTags.isNotEmpty)
          _DetailRow(label: 'Occasions', value: item.occasionTags.join(', ')),
        if (item.notes != null) _DetailRow(label: 'Notes', value: item.notes!),
        const SizedBox(height: Spacing.xl),
        OutlinedButton.icon(
          onPressed: () => context.showSnack('Logged a wear (mock).'),
          icon: const Icon(Icons.add_task_outlined),
          label: const Text('Log a wear'),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label.toUpperCase(), style: context.text.labelSmall),
          ),
          Expanded(
            child: Text(value, style: context.text.bodyLarge!.copyWith(color: DrapeColors.ink)),
          ),
        ],
      ),
    );
  }
}
