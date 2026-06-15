import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/tryon_result.dart';
import '../../../data/providers/repository_providers.dart';

/// Try-On generation state. Null = nothing generated yet.
class TryOnController extends AsyncNotifier<TryOnResult?> {
  @override
  Future<TryOnResult?> build() async => null;

  Future<void> run({required String selfieRef, required String garmentId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(tryOnRepositoryProvider).generate(selfieRef: selfieRef, garmentId: garmentId),
    );
  }

  void reset() => state = const AsyncData(null);
}

final tryOnControllerProvider =
    AsyncNotifierProvider<TryOnController, TryOnResult?>(TryOnController.new);
