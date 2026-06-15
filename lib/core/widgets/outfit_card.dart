import 'package:flutter/material.dart';

import '../../data/models/outfit.dart';
import '../extensions/build_context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'drape_chip.dart';
import 'hoverable.dart';
import 'network_photo.dart';

/// A collage of an outfit's item photos + serif name + occasion chip.
/// The caller resolves [itemImageUrls] from the outfit's itemIds.
class OutfitCard extends StatelessWidget {
  const OutfitCard({
    super.key,
    required this.outfit,
    required this.itemImageUrls,
    this.onTap,
  });

  final Outfit outfit;
  final List<String> itemImageUrls;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final previews = itemImageUrls.take(4).toList();
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Hoverable(
        borderRadius: BorderRadius.circular(Radii.md),
        child: Container(
        decoration: BoxDecoration(
          color: DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: DrapeColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: _Collage(urls: previews),
            ),
            Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(outfit.name, style: context.text.titleLarge)),
                      if (outfit.occasionTags.isNotEmpty)
                        DrapeChip(label: outfit.occasionTags.first, accent: true),
                    ],
                  ),
                  if (outfit.veraNote != null) ...[
                    const SizedBox(height: Spacing.sm),
                    Text(
                      outfit.veraNote!,
                      style: context.text.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _Collage extends StatelessWidget {
  const _Collage({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const PhotoPlaceholder(aspectRatio: 4 / 3);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < urls.length; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          Expanded(child: NetworkPhoto(url: urls[i])),
        ],
      ],
    );
  }
}
