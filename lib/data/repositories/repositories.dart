import 'dart:typed_data';

import '../models/explore_post.dart';
import '../models/item.dart';
import '../models/occasion.dart';
import '../models/outfit.dart';
import '../models/packing_list.dart';
import '../models/shop_recommendation.dart';
import '../models/style_dna.dart';
import '../models/trip.dart';
import '../models/tryon_result.dart';
import '../models/user_profile.dart';
import '../models/wishlist_item.dart';

// Abstract repository interfaces. Every method is async and id-based so a
// Supabase / AI-backed implementation can replace the mocks with zero changes
// to feature code. Write methods exist even though mocks may no-op.

abstract interface class ClosetRepository {
  Future<List<ClothingItem>> getItems();
  Future<ClothingItem?> getItem(String id);
  Future<void> addItem(ClothingItem item);
  Future<void> updateItem(ClothingItem item);
  Future<void> deleteItem(String id);
}

abstract interface class OutfitRepository {
  Future<List<Outfit>> getOutfits();
  Future<Outfit?> getTodaySuggestion();
  Future<List<Outfit>> generateForOccasion(StyleRequest request);
}

abstract interface class TryOnRepository {
  Future<TryOnResult> generate({
    required String selfieRef,
    required String garmentId,
  });
}

abstract interface class StyleDnaRepository {
  Future<StyleDna> getStyleDna();
  Future<StyleDna> refresh();
}

abstract interface class TripRepository {
  Future<List<Trip>> getTrips();
  Future<Trip?> getTrip(String id);
  Future<PackingList?> getPackingList(String tripId);
}

abstract interface class ExploreRepository {
  Future<List<ExplorePost>> getFeed();
}

abstract interface class ShopRepository {
  Future<List<ShopRecommendation>> getRecommendations();
}

abstract interface class WishlistRepository {
  Future<List<WishlistItem>> getItems();
}

abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<void> updateProfile(UserProfile profile);

  /// Uploads a new profile picture and returns the URL to display it at.
  Future<String> uploadAvatar(Uint8List bytes);
}

abstract interface class RecapRepository {
  Future<WardrobeRecap> getRecap();
}

abstract interface class VeraRepository {
  Future<String> greeting();
  Future<List<String>> onboardingPrompts();
}

/// A computed wardrobe recap (stats + Vera narrative). Lives here since it is
/// purely a read aggregate.
class WardrobeRecap {
  const WardrobeRecap({
    required this.totalItems,
    required this.totalWears,
    required this.mostWornItemId,
    required this.bestCostPerWearItemId,
    required this.newThisSeason,
    required this.veraSummary,
  });

  final int totalItems;
  final int totalWears;
  final String mostWornItemId;
  final String bestCostPerWearItemId;
  final int newThisSeason;
  final String veraSummary;
}
