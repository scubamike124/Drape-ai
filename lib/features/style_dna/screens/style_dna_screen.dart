import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/hex_color.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/drape_chip.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/models/style_dna.dart';
import '../providers/style_dna_providers.dart';

class StyleDnaScreen extends ConsumerWidget {
  const StyleDnaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dnaAsync = ref.watch(styleDnaProvider);

    return Scaffold(
      body: AsyncValueView(
        value: dnaAsync,
        onRetry: () => ref.invalidate(styleDnaProvider),
        data: (dna) => _DnaBody(dna: dna, onRefresh: () => ref.invalidate(styleDnaProvider)),
      ),
    );
  }
}

class _DnaBody extends StatelessWidget {
  const _DnaBody({required this.dna, required this.onRefresh});

  final StyleDna dna;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.xxl),
      children: [
        Text('Vera’s read', style: context.text.displaySmall),
        const SizedBox(height: Spacing.md),
        VeraMessage(message: dna.veraRead),
        const SizedBox(height: Spacing.lg),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [for (final w in dna.vibeWords) DrapeChip(label: w, accent: true)],
        ),
        const SizedBox(height: Spacing.xl),
        Text('Your palette', style: context.text.titleLarge),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            for (final hex in dna.topColors) ...[
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.only(right: Spacing.sm),
                    decoration: BoxDecoration(
                      color: hexColor(hex),
                      borderRadius: BorderRadius.circular(Radii.sm),
                      border: Border.all(color: DrapeColors.line),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Spacing.xl),
        Row(
          children: [
            Expanded(child: StatTile(value: '${dna.totalItems}', label: 'Pieces')),
            const SizedBox(width: Spacing.md),
            Expanded(child: StatTile(value: dna.dominantFormality.label, label: 'Mostly')),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        Text('Closet make-up', style: context.text.titleLarge),
        const SizedBox(height: Spacing.md),
        ...dna.categoryBreakdown.entries.map(
          (e) => _BreakdownRow(
            label: e.key.label,
            count: e.value,
            fraction: dna.totalItems == 0 ? 0 : e.value / dna.totalItems,
          ),
        ),
        const SizedBox(height: Spacing.xl),
        OutlinedButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh read'),
        ),
        const SizedBox(height: Spacing.xs),
        Center(child: Text('2 refreshes per day', style: context.text.bodySmall)),
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.count, required this.fraction});

  final String label;
  final int count;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: context.text.bodyLarge!.copyWith(color: DrapeColors.ink))),
              Text('$count', style: context.text.titleSmall),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: DrapeColors.linen,
              color: DrapeColors.clay,
            ),
          ),
        ],
      ),
    );
  }
}
