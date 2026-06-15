import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user_profile.dart';
import '../../../data/providers/repository_providers.dart';

/// Loads then holds an editable copy of the user's profile.
class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() {
    return ref.watch(profileRepositoryProvider).getProfile();
  }

  Future<void> _update(UserProfile Function(UserProfile) edit) async {
    final current = state.value;
    if (current == null) return;
    final next = edit(current);
    state = AsyncData(next);
    await ref.read(profileRepositoryProvider).updateProfile(next);
  }

  Future<void> setPublic(bool value) => _update((p) => p.copyWith(isPublic: value));
  Future<void> setCreator(bool value) => _update((p) => p.copyWith(isCreator: value));
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(ProfileController.new);
