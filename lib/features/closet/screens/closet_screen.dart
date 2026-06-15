import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/dashed_border_box.dart';
import '../../../core/widgets/item_card.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/item.dart';
import '../providers/closet_providers.dart';
import '../widgets/closet_filter_bar.dart';
import '../widgets/review_scan_dialog.dart';

class ClosetScreen extends ConsumerWidget {
  const ClosetScreen({super.key});

  // Real upload: open the OS file picker, then feed the chosen photo(s) into
  // the Review Scan dialog as detected pieces to confirm/edit before saving.
  Future<void> _pick(
    WidgetRef ref,
    BuildContext context, {
    ImageSource source = ImageSource.gallery,
    bool multiple = false,
  }) async {
    final picker = ImagePicker();
    List<XFile> files;
    try {
      if (multiple) {
        files = await picker.pickMultiImage();
      } else {
        final f = await picker.pickImage(source: source);
        files = f == null ? <XFile>[] : [f];
      }
    } catch (_) {
      if (context.mounted) context.showSnack('Couldn’t open the photo picker.');
      return;
    }
    if (files.isEmpty) return; // cancelled

    final current = (ref.read(closetItemsProvider).value ?? const <ClothingItem>[]).length;
    final picks = [
      for (var i = 0; i < files.length; i++)
        ClothingItem(
          id: 'upload_${current + i}_${files[i].name}',
          imageUrl: files[i].path, // blob URL on web; file path on mobile/desktop
          name: _baseName(files[i].name),
          category: Category.tops,
          color: '',
          dominantColorHex: '#C8C2B6',
        ),
    ];
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      barrierColor: DrapeColors.espresso.withValues(alpha: 0.45),
      builder: (_) => ReviewScanDialog(detected: picks),
    );
  }

  static String _baseName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final base = dot > 0 ? fileName.substring(0, dot) : fileName;
    return base.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(closetItemsProvider);
    final filtered = ref.watch(filteredClosetProvider);
    final items = itemsAsync.value ?? const [];
    final count = items.length;
    final wide = MediaQuery.sizeOf(context).width > 900;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(wide ? 56 : Spacing.gutter, Spacing.lg, wide ? 56 : Spacing.gutter, 0),
              sliver: SliverList.list(
                children: [
                  _Header(
                    count: count,
                    wide: wide,
                    onTakePhoto: () => _pick(ref, context, source: ImageSource.camera),
                    onScan: () => _pick(ref, context),
                    onGallery: () => _pick(ref, context, multiple: true),
                    onTryItOn: () => context.go(Routes.tryOn),
                  ),
                  const SizedBox(height: Spacing.lg),
                  TextField(
                    onChanged: ref.read(closetFilterProvider.notifier).setQuery,
                    decoration: const InputDecoration(
                      hintText: 'Search (color, brand, notes…)',
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  const ClosetFilterBar(),
                  const SizedBox(height: Spacing.xl),
                ],
              ),
            ),
            if (count == 0)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(wide ? 56 : Spacing.gutter, 0, wide ? 56 : Spacing.gutter, Spacing.xxl),
                sliver: SliverToBoxAdapter(
                  child: _VeraEmptyNote(count: count, onAdd: () => _pick(ref, context, multiple: true)),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(wide ? 56 : Spacing.gutter, 0, wide ? 56 : Spacing.gutter, Spacing.xxl),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: wide ? 220 : 200,
                    crossAxisSpacing: Spacing.md,
                    mainAxisSpacing: Spacing.lg,
                    childAspectRatio: 0.62,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final shown = filtered.value ?? const [];
                      if (i >= shown.length) return null;
                      final item = shown[i];
                      return ItemCard(
                        item: item,
                        onTap: () => context.push(Routes.itemDetailPath(item.id)),
                      );
                    },
                    childCount: (filtered.value ?? const []).length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.wide,
    required this.onTakePhoto,
    required this.onScan,
    required this.onGallery,
    required this.onTryItOn,
  });

  final int count;
  final bool wide;
  final VoidCallback onTakePhoto;
  final VoidCallback onScan;
  final VoidCallback onGallery;
  final VoidCallback onTryItOn;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final headlineSize = w > 900 ? 44.0 : (w > 480 ? 38.0 : 30.0);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('YOUR CLOSET', style: DrapeTypography.eyebrow()),
        const SizedBox(height: Spacing.sm),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: '$count ', style: DrapeTypography.serif(size: headlineSize, weight: FontWeight.w600)),
            TextSpan(text: 'pieces.', style: DrapeTypography.serifItalic(size: headlineSize, weight: FontWeight.w600, color: DrapeColors.ink)),
          ]),
        ),
        const SizedBox(height: Spacing.sm),
        Text.rich(
          TextSpan(
            style: context.text.bodyMedium,
            children: [
              TextSpan(text: 'Free tier · $count/10 pieces. '),
              TextSpan(
                text: 'Go Pro →',
                style: context.text.bodyMedium!.copyWith(
                  color: DrapeColors.clay,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        _TryItOnButton(onTap: onTryItOn),
      ],
    );

    final actions = Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      alignment: wide ? WrapAlignment.end : WrapAlignment.start,
      children: [
        _ActionPill(icon: Icons.photo_camera_outlined, label: 'Take Photo', onTap: onTakePhoto),
        _ActionPill(icon: Icons.receipt_long_outlined, label: 'Scan receipt', onTap: onScan),
        _ActionPill(icon: Icons.grid_view_rounded, label: 'Choose from Gallery', dark: true, onTap: onGallery),
      ],
    );

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: Spacing.lg),
          Padding(padding: const EdgeInsets.only(top: 36), child: actions),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [left, const SizedBox(height: Spacing.lg), actions],
    );
  }
}

class _TryItOnButton extends StatelessWidget {
  const _TryItOnButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.clayWash,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome, size: 15, color: DrapeColors.clay),
              const SizedBox(width: 8),
              Text(
                'TRY IT ON →',
                style: DrapeTypography.sans(size: 13, weight: FontWeight.w700, letterSpacing: 0.8, color: DrapeColors.clay),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.icon, required this.label, required this.onTap, this.dark = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? DrapeColors.onEspresso : DrapeColors.ink;
    return Material(
      color: dark ? DrapeColors.espresso : DrapeColors.linen,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(label, style: DrapeTypography.sans(size: 14, weight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _VeraEmptyNote extends StatelessWidget {
  const _VeraEmptyNote({required this.count, required this.onAdd});

  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final pct = ((count / 10) * 100).round();
    final w = MediaQuery.sizeOf(context).width;
    final quoteSize = w > 720 ? 32.0 : (w > 420 ? 26.0 : 22.0);
    return DashedBorderBox(
      padding: EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: w > 480 ? 48 : 32),
      child: Column(
        children: [
          Text('A NOTE FROM VERA', style: DrapeTypography.eyebrow()),
          const SizedBox(height: Spacing.lg),
          Text.rich(
            TextSpan(
              style: DrapeTypography.serifItalic(size: quoteSize, weight: FontWeight.w600, color: DrapeColors.ink, height: 1.2),
              children: const [TextSpan(text: '“Show me your closet.\nI’ll do the rest.”')],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Snap or pick a few pieces. The more you add, the sharper my outfit picks get — '
              'aim for 10+ to unlock daily styling.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
          ),
          const SizedBox(height: Spacing.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$count OF 10 ITEMS UPLOADED', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
                    Text('$pct%', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
                  ],
                ),
                const SizedBox(height: Spacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: count / 10,
                    minHeight: 4,
                    backgroundColor: DrapeColors.line,
                    color: DrapeColors.clay,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.xl),
          _AddFirstItemButton(onTap: onAdd),
          const SizedBox(height: Spacing.lg),
          Text(
            'Tip: select 10–20 photos at once in your camera roll — Drape tags every piece for you.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall!.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _AddFirstItemButton extends StatelessWidget {
  const _AddFirstItemButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.espresso,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 18, color: DrapeColors.onEspresso),
              const SizedBox(width: 8),
              Text('Add Your First Item',
                  style: DrapeTypography.sans(size: 15, weight: FontWeight.w600, color: DrapeColors.onEspresso)),
            ],
          ),
        ),
      ),
    );
  }
}
