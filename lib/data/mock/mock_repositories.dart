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
import '../repositories/repositories.dart';
import 'mock_data.dart';
import 'mock_images.dart';

const _latency = Duration(milliseconds: 450);

Future<T> _delayed<T>(T value) => Future.delayed(_latency, () => value);

class MockClosetRepository implements ClosetRepository {
  // Starts empty so the closet shows only what the user adds (scans/uploads).
  // The demo wardrobe in MockData.items is no longer seeded here, but remains
  // available to other features (e.g. recap stats).
  final List<ClothingItem> _items = [];

  @override
  Future<List<ClothingItem>> getItems() => _delayed(List.unmodifiable(_items));

  @override
  Future<ClothingItem?> getItem(String id) =>
      _delayed(_items.where((i) => i.id == id).firstOrNull);

  @override
  Future<void> addItem(ClothingItem item) async {
    await Future<void>.delayed(_latency);
    _items.insert(0, item);
  }

  @override
  Future<void> updateItem(ClothingItem item) async {
    await Future<void>.delayed(_latency);
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i != -1) _items[i] = item;
  }

  @override
  Future<void> deleteItem(String id) async {
    await Future<void>.delayed(_latency);
    _items.removeWhere((e) => e.id == id);
  }
}

class MockOutfitRepository implements OutfitRepository {
  @override
  Future<List<Outfit>> getOutfits() => _delayed(MockData.outfits);

  @override
  Future<Outfit?> getTodaySuggestion() => _delayed(MockData.todaySuggestion);

  @override
  Future<List<Outfit>> generateForOccasion(StyleRequest request) async {
    // Simulate AI generation latency, then return up to 3 outfits tailored
    // (here just a stable slice) to the request.
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final base = MockData.outfits;
    return base.take(3).map((o) {
      return o.copyWith(
        occasionTags: [request.occasion],
        veraNote: 'For “${request.occasion}” — ${o.veraNote}',
      );
    }).toList();
  }
}

class MockTryOnRepository implements TryOnRepository {
  @override
  Future<TryOnResult> generate({
    required String selfieRef,
    required String garmentId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    return TryOnResult(
      id: 'tryon-$garmentId',
      resultImageUrl: MockImages.tryOnResult(garmentId),
      garmentId: garmentId,
      createdAt: DateTime(2026, 6, 15),
    );
  }
}

class MockStyleDnaRepository implements StyleDnaRepository {
  @override
  Future<StyleDna> getStyleDna() => _delayed(MockData.styleDna);

  @override
  Future<StyleDna> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    return MockData.styleDna;
  }
}

class MockTripRepository implements TripRepository {
  @override
  Future<List<Trip>> getTrips() => _delayed(MockData.trips);

  @override
  Future<Trip?> getTrip(String id) =>
      _delayed(MockData.trips.where((t) => t.id == id).firstOrNull);

  @override
  Future<PackingList?> getPackingList(String tripId) =>
      _delayed(MockData.packingLists[tripId]);
}

class MockExploreRepository implements ExploreRepository {
  @override
  Future<List<ExplorePost>> getFeed() => _delayed(MockData.explore);
}

class MockShopRepository implements ShopRepository {
  @override
  Future<List<ShopRecommendation>> getRecommendations() => _delayed(MockData.shop);
}

class MockWishlistRepository implements WishlistRepository {
  @override
  Future<List<WishlistItem>> getItems() => _delayed(MockData.wishlist);
}

class MockProfileRepository implements ProfileRepository {
  UserProfile _profile = MockData.profile;

  @override
  Future<UserProfile> getProfile() => _delayed(_profile);

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await Future<void>.delayed(_latency);
    _profile = profile;
  }

  @override
  Future<String> uploadAvatar(Uint8List bytes) async {
    await Future<void>.delayed(_latency);
    // Mock: no real storage — hand back a stand-in portrait URL.
    return MockImages.fashion('portrait,woman', lock: 31, w: 200, h: 200);
  }
}

class MockRecapRepository implements RecapRepository {
  @override
  Future<WardrobeRecap> getRecap() async {
    await Future<void>.delayed(_latency);
    final items = MockData.items;
    final mostWorn = [...items]..sort((a, b) => b.wornCount.compareTo(a.wornCount));
    final byCpw = items.where((i) => i.costPerWear != null).toList()
      ..sort((a, b) => a.costPerWear!.compareTo(b.costPerWear!));
    return WardrobeRecap(
      totalItems: items.length,
      totalWears: items.fold(0, (s, i) => s + i.wornCount),
      mostWornItemId: mostWorn.first.id,
      bestCostPerWearItemId: byCpw.isNotEmpty ? byCpw.first.id : mostWorn.first.id,
      newThisSeason: 3,
      veraSummary:
          'You wore your closet ${items.fold(0, (s, i) => s + i.wornCount)} times this season — '
          'and leaned hardest on the pieces that earn it. Cost-per-wear is trending down. Well played.',
    );
  }
}

class MockVeraRepository implements VeraRepository {
  @override
  Future<String> greeting() =>
      _delayed('I’m Vera. Show me what you own and I’ll help you actually wear it.');

  @override
  Future<List<String>> onboardingPrompts() => _delayed(const [
        'First — how do you want to feel when you get dressed?',
        'Which colors keep showing up in things you love?',
        'And what sizes should I keep in mind?',
      ]);
}
