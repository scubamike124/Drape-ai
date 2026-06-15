import 'enums.dart';

/// Aggregate read of the user's wardrobe + Vera's interpretation.
class StyleDna {
  const StyleDna({
    required this.totalItems,
    required this.topColors,
    required this.dominantFormality,
    required this.categoryBreakdown,
    required this.veraRead,
    this.vibeWords = const [],
  });

  final int totalItems;
  final List<String> topColors; // hex strings
  final Formality dominantFormality;
  final Map<Category, int> categoryBreakdown;
  final String veraRead; // 2-sentence read
  final List<String> vibeWords;

  StyleDna copyWith({
    int? totalItems,
    List<String>? topColors,
    Formality? dominantFormality,
    Map<Category, int>? categoryBreakdown,
    String? veraRead,
    List<String>? vibeWords,
  }) {
    return StyleDna(
      totalItems: totalItems ?? this.totalItems,
      topColors: topColors ?? this.topColors,
      dominantFormality: dominantFormality ?? this.dominantFormality,
      categoryBreakdown: categoryBreakdown ?? this.categoryBreakdown,
      veraRead: veraRead ?? this.veraRead,
      vibeWords: vibeWords ?? this.vibeWords,
    );
  }
}
