import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/style_dna.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/repositories/repositories.dart';

final styleDnaProvider = FutureProvider<StyleDna>((ref) {
  return ref.watch(styleDnaRepositoryProvider).getStyleDna();
});

final recapProvider = FutureProvider<WardrobeRecap>((ref) {
  return ref.watch(recapRepositoryProvider).getRecap();
});
