/// A styled outfit built from owned item ids.
class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.itemIds,
    this.occasionTags = const [],
    this.coverImageUrl,
    this.veraNote,
  });

  final String id;
  final String name;
  final List<String> itemIds;
  final List<String> occasionTags;
  final String? coverImageUrl;
  final String? veraNote; // Vera's one-line rationale

  Outfit copyWith({
    String? id,
    String? name,
    List<String>? itemIds,
    List<String>? occasionTags,
    String? coverImageUrl,
    String? veraNote,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      itemIds: itemIds ?? this.itemIds,
      occasionTags: occasionTags ?? this.occasionTags,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      veraNote: veraNote ?? this.veraNote,
    );
  }

  @override
  bool operator ==(Object other) => other is Outfit && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
