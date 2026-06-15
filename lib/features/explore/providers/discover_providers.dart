import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/explore_post.dart';
import '../../../data/models/packing_list.dart';
import '../../../data/models/shop_recommendation.dart';
import '../../../data/models/trip.dart';
import '../../../data/models/wishlist_item.dart';
import '../../../data/providers/repository_providers.dart';

final exploreFeedProvider = FutureProvider<List<ExplorePost>>((ref) {
  return ref.watch(exploreRepositoryProvider).getFeed();
});

final shopRecommendationsProvider = FutureProvider<List<ShopRecommendation>>((ref) {
  return ref.watch(shopRepositoryProvider).getRecommendations();
});

final wishlistProvider = FutureProvider<List<WishlistItem>>((ref) {
  return ref.watch(wishlistRepositoryProvider).getItems();
});

final tripsProvider = FutureProvider<List<Trip>>((ref) {
  return ref.watch(tripRepositoryProvider).getTrips();
});

final tripByIdProvider = FutureProvider.family<Trip?, String>((ref, id) {
  return ref.watch(tripRepositoryProvider).getTrip(id);
});

final packingListProvider = FutureProvider.family<PackingList?, String>((ref, tripId) {
  return ref.watch(tripRepositoryProvider).getPackingList(tripId);
});
