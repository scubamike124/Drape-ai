import 'enums.dart';

/// A single garment in the user's closet. Immutable.
class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.imageUrl,
    required this.name,
    required this.category,
    this.subcategory,
    required this.color,
    required this.dominantColorHex,
    this.secondaryColorHex = const [],
    this.pattern = Pattern.solid,
    this.formality = Formality.casual,
    this.material,
    this.brand,
    this.styleTags = const [],
    this.occasionTags = const [],
    this.seasons = const [],
    this.cost,
    this.notes,
    this.wornCount = 0,
    this.quantity = 1,
  });

  final String id;
  final String imageUrl;
  final String name;
  final Category category;
  final String? subcategory;
  final String color; // human label, e.g. "Off-white"
  final String dominantColorHex; // e.g. "#FBFAF7"
  final List<String> secondaryColorHex;
  final Pattern pattern;
  final Formality formality;
  final String? material;
  final String? brand;
  final List<String> styleTags;
  final List<String> occasionTags;
  final List<Season> seasons;
  final double? cost;
  final String? notes;
  final int wornCount;
  final int quantity; // how many identical pieces (from a closet scan)

  double? get costPerWear => (cost != null && wornCount > 0) ? cost! / wornCount : null;

  ClothingItem copyWith({
    String? id,
    String? imageUrl,
    String? name,
    Category? category,
    String? subcategory,
    String? color,
    String? dominantColorHex,
    List<String>? secondaryColorHex,
    Pattern? pattern,
    Formality? formality,
    String? material,
    String? brand,
    List<String>? styleTags,
    List<String>? occasionTags,
    List<Season>? seasons,
    double? cost,
    String? notes,
    int? wornCount,
    int? quantity,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      name: name ?? this.name,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      color: color ?? this.color,
      dominantColorHex: dominantColorHex ?? this.dominantColorHex,
      secondaryColorHex: secondaryColorHex ?? this.secondaryColorHex,
      pattern: pattern ?? this.pattern,
      formality: formality ?? this.formality,
      material: material ?? this.material,
      brand: brand ?? this.brand,
      styleTags: styleTags ?? this.styleTags,
      occasionTags: occasionTags ?? this.occasionTags,
      seasons: seasons ?? this.seasons,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
      wornCount: wornCount ?? this.wornCount,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) => other is ClothingItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
