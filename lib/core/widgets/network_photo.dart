import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
// Local (uploaded) images: file path on mobile/desktop, blob URL on web.
import 'local_file_image_web.dart' if (dart.library.io) 'local_file_image_io.dart';

/// The single image chokepoint. Swap the underlying loader here when moving to
/// Supabase Storage / signed URLs — screens never touch image loading directly.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.aspectRatio,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    // assets/ → bundled image (always available, no network);
    // http(s) → cached loader; otherwise an uploaded local/blob path.
    Widget image;
    if (url.startsWith('assets/')) {
      image = Image.asset(
        url,
        fit: fit,
        errorBuilder: (_, _, _) => const _PhotoFallback(),
      );
    } else if (url.startsWith('http')) {
      image = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        placeholder: (_, _) => const _ShimmerBox(),
        errorWidget: (_, _, _) => const _PhotoFallback(),
      );
    } else {
      image = localFileImage(url, fit, const _PhotoFallback());
    }

    if (aspectRatio != null) {
      image = AspectRatio(aspectRatio: aspectRatio!, child: image);
    }
    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: DrapeColors.linen,
      highlightColor: DrapeColors.paper,
      child: Container(color: DrapeColors.linen),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DrapeColors.linen,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom_outlined, color: DrapeColors.mist, size: 28),
    );
  }
}

/// A simple rounded placeholder used for empty image slots.
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key, this.icon = Icons.checkroom_outlined, this.aspectRatio = 0.75});

  final IconData icon;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: DrapeColors.line),
        ),
        child: Icon(icon, color: DrapeColors.mist, size: 28),
      ),
    );
  }
}
