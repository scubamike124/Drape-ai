import 'enums.dart';

/// User's request to Vera for outfit ideas.
class StyleRequest {
  const StyleRequest({
    required this.occasion,
    this.season,
    this.formality,
    this.freeText = '',
  });

  final String occasion; // e.g. "Dinner date", "Office Monday"
  final Season? season;
  final Formality? formality;
  final String freeText;

  StyleRequest copyWith({
    String? occasion,
    Season? season,
    Formality? formality,
    String? freeText,
  }) {
    return StyleRequest(
      occasion: occasion ?? this.occasion,
      season: season ?? this.season,
      formality: formality ?? this.formality,
      freeText: freeText ?? this.freeText,
    );
  }
}
