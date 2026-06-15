import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/hoverable.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/models/shop_recommendation.dart';
import '../../explore/providers/discover_providers.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recs = ref.watch(shopRecommendationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      body: AsyncValueView(
        value: recs,
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xxl),
          children: [
            const VeraMessage(message: 'A few pieces that would stretch your closet further.'),
            const SizedBox(height: Spacing.lg),
            for (final r in list) ...[
              _ShopRow(rec: r),
              const SizedBox(height: Spacing.lg),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.rec});

  final ShopRecommendation rec;

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      borderRadius: BorderRadius.circular(Radii.md),
      child: Container(
      decoration: BoxDecoration(
        color: DrapeColors.linen,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 110,
            child: NetworkPhoto(url: rec.imageUrl),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(rec.brand.toUpperCase(), style: context.text.labelSmall),
                  const SizedBox(height: 2),
                  Text(rec.title, style: context.text.titleMedium),
                  const SizedBox(height: Spacing.xs),
                  Text('\$${rec.price.toStringAsFixed(0)}', style: context.text.titleSmall),
                  const SizedBox(height: Spacing.sm),
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, size: 13, color: DrapeColors.clay),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(rec.reason,
                            style: context.text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
