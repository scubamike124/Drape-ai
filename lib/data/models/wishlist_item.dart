/// A saved find / wishlist entry.
class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.title,
    required this.brand,
    required this.imageUrl,
    this.price,
    this.sourceUrl,
  });

  final String id;
  final String title;
  final String brand;
  final String imageUrl;
  final double? price;
  final String? sourceUrl;
}
