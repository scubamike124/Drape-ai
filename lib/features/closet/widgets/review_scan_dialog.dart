import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/hex_color.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/item.dart';
import '../../../data/providers/repository_providers.dart';
import '../data/gemini_closet_service.dart';
import '../providers/closet_providers.dart';
// Crops each garment from the closet photo (no-op on web → whole photo).
import '../data/crop_stub.dart' if (dart.library.io) '../data/crop_io.dart';

final _patternLabels = Pattern.values.map((p) => p.label).toList();

Pattern _patternFromLabel(String label) =>
    Pattern.values.firstWhere((p) => p.label == label, orElse: () => Pattern.solid);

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
        material = TextEditingController(text: source.material ?? ''),
        quantity = TextEditingController(text: '${source.quantity}'),
        categoryLabel = _labelFromCategory(source.category),
        patternLabel = source.pattern.label;

  final ClothingItem source;
  final TextEditingController name;
  final TextEditingController color;
  final TextEditingController material;
  final TextEditingController quantity;
  String categoryLabel;
  String patternLabel;
  bool removed = false;

  void dispose() {
    name.dispose();
    color.dispose();
    material.dispose();
    quantity.dispose();
  }

  ClothingItem toItem() => source.copyWith(
        name: name.text.trim().isEmpty ? source.name : name.text.trim(),
        color: color.text.trim().isEmpty ? source.color : color.text.trim(),
        category: _categoryFromLabel(categoryLabel),
        pattern: _patternFromLabel(patternLabel),
        material: material.text.trim().isEmpty ? source.material : material.text.trim(),
        quantity: int.tryParse(quantity.text.trim()) ?? source.quantity,
      );
}

/// "Scan my closet": takes ONE photo, asks Gemini to inventory every garment
/// (grouped by type + colour with counts + bounding boxes), crops a thumbnail
/// per group, then shows an editable review list to save into the closet.
class ReviewScanDialog extends ConsumerStatefulWidget {
  const ReviewScanDialog({super.key, required this.photoBytes, required this.photoUrl});

  final Uint8List photoBytes;
  final String photoUrl; // fallback image if a crop can't be produced

  @override
  ConsumerState<ReviewScanDialog> createState() => _ReviewScanDialogState();
}

class _ReviewScanDialogState extends ConsumerState<ReviewScanDialog> {
  bool _scanning = true;
  bool _saving = false;
  String? _error;
  final List<_ScanRow> _rows = [];

  @override
  void initState() {
    super.initState();
    _runScan();
  }

  /// One Gemini call inventories the whole closet; then crop each group's
  /// representative garment into its own thumbnail.
  Future<void> _runScan() async {
    try {
      final groups = await GeminiClosetService.scan(widget.photoBytes);
      final ts = DateTime.now().millisecondsSinceEpoch;
      final items = <ClothingItem>[];
      for (var i = 0; i < groups.length; i++) {
        final g = groups[i];
        final cropPath = await cropGarment(widget.photoBytes, g.box, '${ts}_$i');
        items.add(ClothingItem(
          id: 'scan_${ts}_$i',
          imageUrl: cropPath ?? widget.photoUrl,
          name: g.name,
          category: g.category,
          color: g.color,
          dominantColorHex: g.colorHex,
          quantity: g.count,
        ));
      }
      if (!mounted) return;
      setState(() {
        _rows.addAll(items.map(_ScanRow.new));
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _scanning = false;
      });
    }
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
    final n = _keptCount;
    try {
      for (final r in _rows.where((r) => !r.removed)) {
        await repo.addItem(r.toItem());
      }
      ref.invalidate(closetItemsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      context.showSnack('Saved $n piece${n == 1 ? '' : 's'} to your closet.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnack('Couldn’t save to your closet: $e');
    }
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
          child: _scanning
              ? const _ScanningView()
              : _error != null
                  ? _ErrorView(message: _error!, onClose: () => Navigator.of(context).pop())
                  : _buildReview(wide),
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
        const SizedBox(height: Spacing.sm),
        Text('Review the results. Scan additional sections for any missed clothing.',
            style: context.text.bodyMedium),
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
                      onChangedPattern: (label) => setState(() => _rows[i].patternLabel = label),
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
          Text('Scanning your closet…',
              style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink)),
          const SizedBox(height: Spacing.sm),
          Text('For best results, scan up to 20 visible clothing items per photo. Hidden or overlapping items may be missed.',
              textAlign: TextAlign.center, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onClose});

  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: DrapeColors.error, size: 32),
          const SizedBox(height: Spacing.md),
          Text('Couldn’t scan that photo',
              style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink)),
          const SizedBox(height: Spacing.sm),
          Text(message, textAlign: TextAlign.center, style: context.text.bodySmall),
          const SizedBox(height: Spacing.lg),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: DrapeColors.espresso),
            onPressed: onClose,
            child: const Text('Close'),
          ),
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
    required this.onChangedPattern,
    required this.onRemove,
  });

  final _ScanRow row;
  final bool wide;
  final ValueChanged<String> onChangedCategory;
  final ValueChanged<String> onChangedPattern;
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
              Expanded(child: _ColorField(row: row)),
            ],
          )
        else ...[
          _CategoryField(value: row.categoryLabel, onChanged: onChangedCategory),
          const SizedBox(height: Spacing.md),
          _ColorField(row: row),
        ],
        const SizedBox(height: Spacing.md),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _PatternField(value: row.patternLabel, onChanged: onChangedPattern)),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: _Field(
                  label: 'Material',
                  child: TextField(controller: row.material, decoration: const InputDecoration(isDense: true)),
                ),
              ),
            ],
          )
        else ...[
          _PatternField(value: row.patternLabel, onChanged: onChangedPattern),
          const SizedBox(height: Spacing.md),
          _Field(
            label: 'Material',
            child: TextField(controller: row.material, decoration: const InputDecoration(isDense: true)),
          ),
        ],
        const SizedBox(height: Spacing.md),
        _Field(
          label: 'How many',
          child: TextField(
            controller: row.quantity,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(isDense: true, prefixText: '× '),
          ),
        ),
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

/// The Color row: a swatch of the auto-detected dominant colour + an editable
/// colour-name field.
class _ColorField extends StatelessWidget {
  const _ColorField({required this.row});

  final _ScanRow row;

  @override
  Widget build(BuildContext context) {
    return _Field(
      label: 'Color',
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: hexColor(row.source.dominantColorHex),
              shape: BoxShape.circle,
              border: Border.all(color: DrapeColors.line),
            ),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: TextField(controller: row.color, decoration: const InputDecoration(isDense: true)),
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

class _PatternField extends StatelessWidget {
  const _PatternField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Field(
      label: 'Pattern',
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isDense: true,
        decoration: const InputDecoration(isDense: true),
        items: [
          for (final p in _patternLabels)
            DropdownMenuItem(value: p, child: Text(p, style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
