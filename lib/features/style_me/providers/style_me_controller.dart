import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/occasion.dart';
import '../../../data/models/outfit.dart';
import '../../../data/providers/repository_providers.dart';

/// Holds the result of a Style Me generation. Null state = not yet run.
class StyleMeController extends AsyncNotifier<List<Outfit>?> {
  @override
  Future<List<Outfit>?> build() async => null;

  Future<void> generate(StyleRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(outfitRepositoryProvider).generateForOccasion(request),
    );
  }

  void reset() => state = const AsyncData(null);
}

final styleMeControllerProvider =
    AsyncNotifierProvider<StyleMeController, List<Outfit>?>(StyleMeController.new);
