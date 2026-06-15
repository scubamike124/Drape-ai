import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/item_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/repositories/repositories.dart';
import '../../closet/providers/closet_providers.dart';
import '../../style_dna/providers/style_dna_providers.dart';

class RecapScreen extends ConsumerWidget {
  const RecapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recapAsync = ref.watch(recapProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Recap')),
      body: AsyncValueView(
        value: recapAsync,
        data: (recap) => _RecapBody(recap: recap),
      ),
    );
  }
}

class _RecapBody extends ConsumerWidget {
  const _RecapBody({required this.recap});

  final WardrobeRecap recap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(closetItemsProvider).value ?? const [];
    final byId = {for (final i in items) i.id: i};
    final mostWorn = byId[recap.mostWornItemId];
    final bestValue = byId[recap.bestCostPerWearItemId];

    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xxl),
      children: [
        Text('Your season', style: context.text.displaySmall),
        const SizedBox(height: Spacing.md),
        VeraMessage(message: recap.veraSummary),
        const SizedBox(height: Spacing.xl),
        Row(
          children: [
            Expanded(child: StatTile(value: '${recap.totalWears}', label: 'Total wears')),
            const SizedBox(width: Spacing.md),
            Expanded(child: StatTile(value: '${recap.totalItems}', label: 'Pieces')),
            const SizedBox(width: Spacing.md),
            Expanded(child: StatTile(value: '${recap.newThisSeason}', label: 'New')),
          ],
        ),
        const SizedBox(height: Spacing.xl),
        if (mostWorn != null) ...[
          Text('Most worn', style: context.text.titleLarge),
          const SizedBox(height: Spacing.md),
          SizedBox(
            width: 180,
            child: ItemCard(item: mostWorn),
          ),
          const SizedBox(height: Spacing.xl),
        ],
        if (bestValue != null) ...[
          Text('Best value', style: context.text.titleLarge),
          const SizedBox(height: Spacing.xs),
          Text(
            bestValue.costPerWear != null
                ? '\$${bestValue.costPerWear!.toStringAsFixed(2)} per wear'
                : '',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Spacing.md),
          SizedBox(width: 180, child: ItemCard(item: bestValue)),
        ],
      ],
    );
  }
}
