import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/item.dart';
import '../../../data/providers/repository_providers.dart';
import '../providers/closet_providers.dart';

const _categoryLabels = ['TOP', 'BOTTOM', 'DRESS', 'OUTERWEAR', 'SHOES', 'ACCESSORY', 'BAG', 'OTHER'];

Category _categoryFromLabel(String label) => switch (label) {
      'TOP' => Category.tops,
      'BOTTOM' => Category.bottoms,
      'DRESS' => Category.dresses,
      'OUTERWEAR' => Category.outerwear,
      'SHOES' => Category.shoes,
      'ACCESSORY' => Category.accessories,
      'BAG' => Category.bags,
      _ => Category.accessories,
    };

String _labelFromCategory(Category c) => switch (c) {
      Category.tops => 'TOP',
      Category.bottoms => 'BOTTOM',
      Category.dresses => 'DRESS',
      Category.outerwear => 'OUTERWEAR',
      Category.shoes => 'SHOES',
      Category.accessories => 'ACCESSORY',
      Category.bags => 'BAG',
    };

/// Editable state for one detected garment row.
class _ScanRow {
  _ScanRow(this.source)
      : name = TextEditingController(text: source.name),
        color = TextEditingController(text: source.color),
        categoryLabel = _labelFromCategory(source.category);

  final ClothingItem source;
  final TextEditingController name;
  final TextEditingController color;
  String categoryLabel;
  bool removed = false;

  void dispose() {
    name.dispose();
    color.dispose();
  }

  ClothingItem toItem() => source.copyWith(
        name: name.text.trim().isEmpty ? source.name : name.text.trim(),
        color: color.text.trim().isEmpty ? source.color : color.text.trim(),
        category: _categoryFromLabel(categoryLabel),
      );
}

/// Simulated upload → scan → review flow. Shows a brief "reading photos"
/// state, then an editable list of detected pieces to save into the closet.
class ReviewScanDialog extends ConsumerStatefulWidget {
  const ReviewScanDialog({super.key, required this.detected});

  final List<ClothingItem> detected;

  @override
  ConsumerState<ReviewScanDialog> createState() => _ReviewScanDialogState();
}

class _ReviewScanDialogState extends ConsumerState<ReviewScanDialog> {
  bool _scanning = true;
  bool _saving = false;
  late final List<_ScanRow> _rows = widget.detected.map(_ScanRow.new).toList();

  @override
  void initState() {
    super.initState();
    // Simulate the upload + AI detection latency.
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _scanning = false);
    });
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  int get _keptCount => _rows.where((r) => !r.removed).length;

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = ref.read(closetRepositoryProvider);
    for (final r in _rows.where((r) => !r.removed)) {
      await repo.addItem(r.toItem());
    }
    ref.invalidate(closetItemsProvider);
    if (!mounted) return;
    final n = _keptCount;
    Navigator.of(context).pop();
    context.showSnack('Saved $n piece${n == 1 ? '' : 's'} to your closet.');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 640;
    return Dialog(
      backgroundColor: DrapeColors.paper,
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 40 : Spacing.md, vertical: Spacing.xl),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: EdgeInsets.all(wide ? Spacing.xl : Spacing.lg),
          child: _scanning ? const _ScanningView() : _buildReview(wide),
        ),
      ),
    );
  }

  Widget _buildReview(bool wide) {
    final n = _keptCount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('REVIEW SCAN', style: DrapeTypography.eyebrow()),
                  const SizedBox(height: 4),
                  Text('$n piece${n == 1 ? '' : 's'} detected',
                      style: DrapeTypography.serifItalic(size: 26, weight: FontWeight.w600, color: DrapeColors.ink)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: DrapeColors.slate),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (var i = 0; i < _rows.length; i++)
                  if (!_rows[i].removed) ...[
                    _ScanRowCard(
                      row: _rows[i],
                      wide: wide,
                      onChangedCategory: (label) => setState(() => _rows[i].categoryLabel = label),
                      onRemove: _keptCount > 1 ? () => setState(() => _rows[i].removed = true) : null,
                    ),
                    const SizedBox(height: Spacing.md),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              flex: 2,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: DrapeColors.espresso),
                onPressed: (_saving || n == 0) ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.onEspresso))
                    : Text('Save $n piece${n == 1 ? '' : 's'} →'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ScanningView extends StatelessWidget {
  const _ScanningView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 28, width: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: DrapeColors.clay),
          ),
          const SizedBox(height: Spacing.lg),
          Text('Reading your photos…',
              style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink)),
          const SizedBox(height: Spacing.sm),
          Text('Detecting garments, colors, and tags.', style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

class _ScanRowCard extends StatelessWidget {
  const _ScanRowCard({
    required this.row,
    required this.wide,
    required this.onChangedCategory,
    required this.onRemove,
  });

  final _ScanRow row;
  final bool wide;
  final ValueChanged<String> onChangedCategory;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final thumb = ClipRRect(
      borderRadius: BorderRadius.circular(Radii.sm),
      child: SizedBox(
        width: wide ? 84 : 64,
        height: wide ? 104 : 80,
        child: NetworkPhoto(url: row.source.imageUrl),
      ),
    );

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Field(
          label: 'Garment',
          child: TextField(controller: row.name, decoration: const InputDecoration(isDense: true)),
        ),
        const SizedBox(height: Spacing.md),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _CategoryField(value: row.categoryLabel, onChanged: onChangedCategory)),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: _Field(
                  label: 'Color',
                  child: TextField(controller: row.color, decoration: const InputDecoration(isDense: true)),
                ),
              ),
            ],
          )
        else ...[
          _CategoryField(value: row.categoryLabel, onChanged: onChangedCategory),
          const SizedBox(height: Spacing.md),
          _Field(
            label: 'Color',
            child: TextField(controller: row.color, decoration: const InputDecoration(isDense: true)),
          ),
        ],
      ],
    );

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: DrapeColors.linen,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (onRemove != null)
            SizedBox(
              height: 24,
              child: IconButton(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 20, color: DrapeColors.slate),
                onPressed: onRemove,
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              thumb,
              const SizedBox(width: Spacing.md),
              Expanded(child: fields),
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Field(
      label: 'Category',
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isDense: true,
        decoration: const InputDecoration(isDense: true),
        items: [
          for (final c in _categoryLabels)
            DropdownMenuItem(value: c, child: Text(c, style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
