import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingAnswers {
  const OnboardingAnswers({
    this.vibes = const {},
    this.palette = const {},
    this.topSize = '',
    this.bottomSize = '',
    this.shoeSize = '',
  });

  final Set<String> vibes;
  final Set<String> palette; // hex strings
  final String topSize;
  final String bottomSize;
  final String shoeSize;

  OnboardingAnswers copyWith({
    Set<String>? vibes,
    Set<String>? palette,
    String? topSize,
    String? bottomSize,
    String? shoeSize,
  }) {
    return OnboardingAnswers(
      vibes: vibes ?? this.vibes,
      palette: palette ?? this.palette,
      topSize: topSize ?? this.topSize,
      bottomSize: bottomSize ?? this.bottomSize,
      shoeSize: shoeSize ?? this.shoeSize,
    );
  }
}

class OnboardingController extends Notifier<OnboardingAnswers> {
  @override
  OnboardingAnswers build() => const OnboardingAnswers();

  void toggleVibe(String v) {
    final next = {...state.vibes};
    next.contains(v) ? next.remove(v) : next.add(v);
    state = state.copyWith(vibes: next);
  }

  void togglePalette(String hex) {
    final next = {...state.palette};
    next.contains(hex) ? next.remove(hex) : next.add(hex);
    state = state.copyWith(palette: next);
  }

  void setTopSize(String v) => state = state.copyWith(topSize: v);
  void setBottomSize(String v) => state = state.copyWith(bottomSize: v);
  void setShoeSize(String v) => state = state.copyWith(shoeSize: v);
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingAnswers>(OnboardingController.new);
