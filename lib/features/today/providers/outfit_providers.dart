import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/mock/mock_data.dart';
import '../../../data/models/outfit.dart';
import '../../../data/providers/repository_providers.dart';

/// Today's single suggestion from Vera.
final todaySuggestionProvider = FutureProvider<Outfit?>((ref) {
  return ref.watch(outfitRepositoryProvider).getTodaySuggestion();
});

/// All saved outfits.
final outfitsProvider = FutureProvider<List<Outfit>>((ref) {
  return ref.watch(outfitRepositoryProvider).getOutfits();
});

/// Resolves an outfit's itemIds to image URLs from the full garment catalog
/// (independent of what's currently in the closet, so collages always render).
List<String> outfitImageUrls(Outfit outfit) {
  final byId = {for (final i in MockData.items) i.id: i};
  return outfit.itemIds
      .map((id) => byId[id]?.imageUrl)
      .whereType<String>()
      .toList();
}
