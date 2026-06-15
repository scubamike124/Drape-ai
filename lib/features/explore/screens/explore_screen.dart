import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/hoverable.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/explore_post.dart';
import '../providers/discover_providers.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(exploreFeedProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: AsyncValueView(
        value: feed,
        data: (posts) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.sm, Spacing.gutter, Spacing.xl),
          // Auto-fit columns: tiles cap at ~240px, so they stay a sensible size
          // (more columns on desktop, ~2 on phones) instead of huge 2-up tiles.
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            crossAxisSpacing: Spacing.md,
            mainAxisSpacing: Spacing.md,
            childAspectRatio: 0.7,
          ),
          itemCount: posts.length,
          itemBuilder: (context, i) => _ExploreTile(post: posts[i]),
        ),
      ),
    );
  }
}

class _ExploreTile extends StatelessWidget {
  const _ExploreTile({required this.post});

  final ExplorePost post;

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      borderRadius: BorderRadius.circular(Radii.md),
      child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetworkPhoto(url: post.imageUrl),
                Positioned(
                  top: Spacing.sm,
                  right: Spacing.sm,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: DrapeColors.paper,
                    child: Icon(
                      post.saved ? Icons.bookmark : Icons.bookmark_border,
                      size: 18,
                      color: DrapeColors.clay,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('@${post.authorHandle}', style: context.text.labelSmall),
                const SizedBox(height: 2),
                Text(
                  post.caption,
                  style: context.text.titleSmall!.copyWith(color: DrapeColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.favorite, size: 12, color: DrapeColors.mist),
                    const SizedBox(width: 4),
                    Text('${post.likes}', style: context.text.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
