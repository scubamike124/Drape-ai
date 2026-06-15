import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/packing_list.dart';
import '../../explore/providers/discover_providers.dart';

class PackScreen extends ConsumerStatefulWidget {
  const PackScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends ConsumerState<PackScreen> {
  // Local checked-state overlay so toggles feel live without a backend.
  final Set<String> _toggled = {};

  String _key(int s, int i) => '$s:$i';

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(packingListProvider(widget.tripId));

    return Scaffold(
      appBar: AppBar(title: const Text('Packing list')),
      body: AsyncValueView(
        value: listAsync,
        data: (list) {
          if (list == null) {
            return const EmptyState(
              title: 'No list yet',
              message: 'Plan a few outfits and Vera will draft what to pack.',
              showVera: false,
            );
          }
          return _PackBody(
            list: list,
            isPacked: (s, i, base) => _toggled.contains(_key(s, i)) ? !base : base,
            onToggle: (s, i) => setState(() {
              final k = _key(s, i);
              _toggled.contains(k) ? _toggled.remove(k) : _toggled.add(k);
            }),
          );
        },
      ),
    );
  }
}

class _PackBody extends StatelessWidget {
  const _PackBody({required this.list, required this.isPacked, required this.onToggle});

  final PackingList list;
  final bool Function(int section, int index, bool base) isPacked;
  final void Function(int section, int index) onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xxl),
      children: [
        for (var s = 0; s < list.sections.length; s++) ...[
          Padding(
            padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.sm),
            child: Text(list.sections[s].title.toUpperCase(), style: context.text.labelSmall),
          ),
          for (var i = 0; i < list.sections[s].items.length; i++)
            _PackRow(
              item: list.sections[s].items[i],
              packed: isPacked(s, i, list.sections[s].items[i].packed),
              onToggle: () => onToggle(s, i),
            ),
        ],
      ],
    );
  }
}

class _PackRow extends StatelessWidget {
  const _PackRow({required this.item, required this.packed, required this.onToggle});

  final PackingItem item;
  final bool packed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Row(
          children: [
            Icon(
              packed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: packed ? DrapeColors.clay : DrapeColors.mist,
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Text(
                item.label,
                style: context.text.bodyLarge!.copyWith(
                  color: packed ? DrapeColors.mist : DrapeColors.ink,
                  decoration: packed ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
