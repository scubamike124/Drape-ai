/// A shop recommendation surfaced by Vera to fill wardrobe gaps.
class ShopRecommendation {
  const ShopRecommendation({
    required this.id,
    required this.title,
    required this.brand,
    required this.imageUrl,
    required this.price,
    required this.reason,
  });

  final String id;
  final String title;
  final String brand;
  final String imageUrl;
  final double price;
  final String reason; // Vera's rationale, e.g. "Fills your neutral-knit gap"
}
