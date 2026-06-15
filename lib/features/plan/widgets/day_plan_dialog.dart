import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/item.dart';
import '../../closet/providers/closet_providers.dart';
import '../providers/week_plan_provider.dart';

final _fullDate = DateFormat('EEEE, MMMM d');

void showDayPlanDialog(BuildContext context, DateTime date) {
  showDialog<void>(
    context: context,
    barrierColor: DrapeColors.espresso.withValues(alpha: 0.45),
    builder: (_) => DayPlanDialog(date: date),
  );
}

class DayPlanDialog extends ConsumerStatefulWidget {
  const DayPlanDialog({super.key, required this.date});

  final DateTime date;

  @override
  ConsumerState<DayPlanDialog> createState() => _DayPlanDialogState();
}

class _DayPlanDialogState extends ConsumerState<DayPlanDialog> {
  late final TextEditingController _occasion;
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    final plan = ref.read(weekPlanProvider.notifier).planFor(widget.date);
    _occasion = TextEditingController(text: plan.occasion);
    _selected = {...plan.itemIds};
  }

  @override
  void dispose() {
    _occasion.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(weekPlanProvider.notifier).save(
          widget.date,
          DayPlan(occasion: _occasion.text.trim(), itemIds: _selected.toList()),
        );
    Navigator.of(context).pop();
  }

  void _clear() {
    ref.read(weekPlanProvider.notifier).clear(widget.date);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 560;
    final items = ref.watch(closetItemsProvider).value ?? const <ClothingItem>[];

    return Dialog(
      backgroundColor: DrapeColors.paper,
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 40 : 12, vertical: Spacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
        child: Padding(
          padding: EdgeInsets.all(wide ? Spacing.xl : Spacing.lg),
          child: Column(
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
                        Text('PLAN', style: DrapeTypography.eyebrow()),
                        const SizedBox(height: 4),
                        Text(_fullDate.format(widget.date),
                            style: DrapeTypography.serifItalic(size: 24, weight: FontWeight.w600, color: DrapeColors.ink)),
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
              TextField(
                controller: _occasion,
                decoration: const InputDecoration(hintText: 'Occasion (optional)'),
              ),
              const SizedBox(height: Spacing.lg),
              Flexible(
                child: items.isEmpty
                    ? _EmptyCloset()
                    : SingleChildScrollView(
                        child: Wrap(
                          spacing: Spacing.md,
                          runSpacing: Spacing.md,
                          children: [
                            for (final item in items)
                              _SelectableItem(
                                item: item,
                                selected: _selected.contains(item.id),
                                onTap: () => setState(() {
                                  _selected.contains(item.id)
                                      ? _selected.remove(item.id)
                                      : _selected.add(item.id);
                                }),
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: Spacing.lg),
              Row(
                children: [
                  Text('${_selected.length} piece${_selected.length == 1 ? '' : 's'} selected',
                      style: context.text.bodyMedium),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(foregroundColor: DrapeColors.slate),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: Spacing.sm),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: DrapeColors.espresso,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    onPressed: _selected.isEmpty && _occasion.text.trim().isEmpty ? _clear : _save,
                    child: Text(_selected.isEmpty && _occasion.text.trim().isEmpty ? 'Clear day' : 'Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCloset extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
      child: Column(
        children: [
          const Icon(Icons.checkroom_outlined, color: DrapeColors.mist, size: 28),
          const SizedBox(height: Spacing.sm),
          Text('Add pieces to your closet to plan a day.',
              textAlign: TextAlign.center, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

class _SelectableItem extends StatelessWidget {
  const _SelectableItem({required this.item, required this.selected, required this.onTap});

  final ClothingItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 110,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.sm),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.sm),
                      border: Border.all(
                        color: selected ? DrapeColors.clay : DrapeColors.line,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.sm),
                      child: SizedBox(
                        height: 130,
                        width: 110,
                        child: NetworkPhoto(url: item.imageUrl),
                      ),
                    ),
                  ),
                ),
                if (selected)
                  const Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: DrapeColors.clay,
                      child: Icon(Icons.check, size: 14, color: DrapeColors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.name,
                style: context.text.labelSmall!.copyWith(color: DrapeColors.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
