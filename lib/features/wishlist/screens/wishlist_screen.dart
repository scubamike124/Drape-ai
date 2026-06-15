import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hoverable.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/wishlist_item.dart';
import '../../explore/providers/discover_providers.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Finds')),
      body: AsyncValueView(
        value: wishlist,
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'Nothing saved yet',
              message: 'Tap the bookmark on anything you love and it’ll land here.',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xl),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: Spacing.md,
              mainAxisSpacing: Spacing.lg,
              childAspectRatio: 0.66,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _WishlistTile(item: items[i]),
          );
        },
      ),
    );
  }
}

class _WishlistTile extends StatelessWidget {
  const _WishlistTile({required this.item});

  final WishlistItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Hoverable(
            borderRadius: BorderRadius.circular(Radii.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.md),
              child: NetworkPhoto(url: item.imageUrl),
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Text(item.brand.toUpperCase(), style: context.text.labelSmall),
        const SizedBox(height: 2),
        Text(item.title,
            style: context.text.titleSmall!.copyWith(color: DrapeColors.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        if (item.price != null)
          Text('\$${item.price!.toStringAsFixed(0)}', style: context.text.bodySmall),
      ],
    );
  }
}
