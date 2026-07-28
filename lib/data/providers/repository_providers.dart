import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_repositories.dart';
import '../repositories/repositories.dart';
import '../supabase/supabase_closet_repository.dart';
import '../supabase/supabase_profile_repository.dart';

// THE SINGLE SWAP POINT.
// Phase 2 swaps each Mock... for a Supabase/AI-backed implementation here;
// nothing in features/ changes.

final closetRepositoryProvider = Provider<ClosetRepository>((ref) => SupabaseClosetRepository());
final outfitRepositoryProvider = Provider<OutfitRepository>((ref) => MockOutfitRepository());
final tryOnRepositoryProvider = Provider<TryOnRepository>((ref) => MockTryOnRepository());
final styleDnaRepositoryProvider = Provider<StyleDnaRepository>((ref) => MockStyleDnaRepository());
final tripRepositoryProvider = Provider<TripRepository>((ref) => MockTripRepository());
final exploreRepositoryProvider = Provider<ExploreRepository>((ref) => MockExploreRepository());
final shopRepositoryProvider = Provider<ShopRepository>((ref) => MockShopRepository());
final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) => MockWishlistRepository());
final profileRepositoryProvider = Provider<ProfileRepository>((ref) => SupabaseProfileRepository());
final recapRepositoryProvider = Provider<RecapRepository>((ref) => MockRecapRepository());
final veraRepositoryProvider = Provider<VeraRepository>((ref) => MockVeraRepository());
