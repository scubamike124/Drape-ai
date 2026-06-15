import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/models/item.dart';
import '../../closet/providers/closet_providers.dart';
import '../providers/tryon_controller.dart';

class TryOnScreen extends ConsumerStatefulWidget {
  const TryOnScreen({super.key});

  @override
  ConsumerState<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends ConsumerState<TryOnScreen> {
  bool _hasSelfie = false;
  String? _garmentId;

  bool get _ready => _hasSelfie && _garmentId != null;

  void _run() {
    if (!_ready) return;
    ref.read(tryOnControllerProvider.notifier).run(selfieRef: 'mock-selfie', garmentId: _garmentId!);
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(tryOnControllerProvider);
    final items = ref.watch(closetItemsProvider).value ?? const <ClothingItem>[];

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.xxl),
        children: [
          Text('Try-On', style: context.text.displaySmall),
          const SizedBox(height: Spacing.lg),
          const VeraMessage(
            message: 'Add a selfie and pick a piece — I’ll show you wearing it before you commit.',
          ),
          const SizedBox(height: Spacing.xl),
          Text('1 · Your selfie', style: context.text.titleLarge),
          const SizedBox(height: Spacing.md),
          _SelfieSlot(
            hasSelfie: _hasSelfie,
            onTap: () => setState(() => _hasSelfie = !_hasSelfie),
          ),
          const SizedBox(height: Spacing.xl),
          Text('2 · Pick a garment', style: context.text.titleLarge),
          const SizedBox(height: Spacing.md),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: Spacing.md),
              itemBuilder: (context, i) {
                final item = items[i];
                final selected = _garmentId == item.id;
                return GestureDetector(
                  onTap: () => setState(() => _garmentId = item.id),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.md),
                        border: Border.all(
                          color: selected ? DrapeColors.clay : DrapeColors.line,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: NetworkPhoto(url: item.imageUrl),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: Spacing.xl),
          FilledButton(
            onPressed: _ready ? _run : null,
            child: const Text('Generate try-on'),
          ),
          const SizedBox(height: Spacing.xl),
          result.when(
            data: (r) => r == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Result', style: context.text.titleLarge),
                      const SizedBox(height: Spacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(Radii.lg),
                        child: NetworkPhoto(url: r.resultImageUrl, aspectRatio: 3 / 4),
                      ),
                    ],
                  ),
            loading: () => const _TryOnGenerating(),
            error: (_, _) => Text('Generation failed. Try again?', style: context.text.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _SelfieSlot extends StatelessWidget {
  const _SelfieSlot({required this.hasSelfie, required this.onTap});

  final bool hasSelfie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: hasSelfie ? DrapeColors.clayWash : DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: hasSelfie ? DrapeColors.clay : DrapeColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasSelfie ? Icons.check_circle_outline : Icons.add_a_photo_outlined,
              size: 32,
              color: hasSelfie ? DrapeColors.clay : DrapeColors.ink,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              hasSelfie ? 'Selfie added (mock)' : 'Tap to add a selfie',
              style: context.text.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _TryOnGenerating extends StatelessWidget {
  const _TryOnGenerating();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: DrapeColors.clayWash,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: DrapeColors.clay),
          const SizedBox(height: Spacing.md),
          Text('Generating your try-on…', style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
