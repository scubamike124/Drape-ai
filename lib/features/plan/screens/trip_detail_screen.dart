import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/outfit_card.dart';
import '../../../data/models/outfit.dart';
import '../../../data/models/trip.dart';
import '../../explore/providers/discover_providers.dart';
import '../../today/providers/outfit_providers.dart';

final _fmt = DateFormat('EEE, MMM d');

class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripByIdProvider(tripId));

    return Scaffold(
      appBar: AppBar(),
      body: AsyncValueView(
        value: tripAsync,
        data: (trip) => trip == null
            ? const Center(child: Text('Trip not found'))
            : _TripBody(trip: trip),
      ),
    );
  }
}

class _TripBody extends ConsumerWidget {
  const _TripBody({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfits = ref.watch(outfitsProvider).value ?? const [];
    final byId = {for (final o in outfits) o.id: o};
    final planned = trip.plannedOutfitIds.map((id) => byId[id]).whereType<Outfit>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, 0, Spacing.gutter, Spacing.xxl),
      children: [
        if (trip.coverImageUrl != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.lg),
            child: NetworkPhoto(url: trip.coverImageUrl!, aspectRatio: 16 / 9),
          ),
        const SizedBox(height: Spacing.lg),
        Text(trip.title, style: context.text.displaySmall),
        const SizedBox(height: Spacing.xs),
        Text(
          '${trip.destination}  ·  ${_fmt.format(trip.startDate)} – ${_fmt.format(trip.endDate)}',
          style: context.text.bodyMedium,
        ),
        const SizedBox(height: Spacing.lg),
        FilledButton.icon(
          onPressed: () => context.push(Routes.packPath(trip.id)),
          icon: const Icon(Icons.checklist_outlined),
          label: const Text('View packing list'),
        ),
        const SizedBox(height: Spacing.xl),
        Text('Planned outfits', style: context.text.titleLarge),
        const SizedBox(height: Spacing.md),
        for (final o in planned) ...[
          OutfitCard(outfit: o, itemImageUrls: outfitImageUrls(o)),
          const SizedBox(height: Spacing.lg),
        ],
      ],
    );
  }
}
