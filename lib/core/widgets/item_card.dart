import 'package:flutter/material.dart';

import '../../data/models/item.dart';
import '../extensions/build_context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hoverable.dart';
import 'network_photo.dart';

/// Photo-forward closet tile (3:4). Optional caption below.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.showCaption = true,
  });

  final ClothingItem item;
  final VoidCallback? onTap;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hoverable(
            borderRadius: BorderRadius.circular(Radii.md),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.md),
              child: Stack(
                children: [
                  NetworkPhoto(url: item.imageUrl, aspectRatio: 3 / 4),
                  if (item.quantity > 1)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: DrapeColors.espresso.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '×${item.quantity}',
                          style: context.text.labelSmall!.copyWith(
                            color: DrapeColors.onEspresso,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (showCaption) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              (item.brand ?? item.category.label).toUpperCase(),
              style: context.text.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              item.name,
              style: context.text.titleSmall!.copyWith(color: DrapeColors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
