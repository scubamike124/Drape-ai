/// Deterministic placeholder image URLs for the design phase.
///
/// Uses picsum.photos with stable seeds so the grid never reshuffles across
/// reloads. This is the ONLY place mock image URLs live; swap to Supabase
/// Storage / AI-generated URLs later without touching screens.
abstract final class MockImages {
  static String seeded(String seed, {int w = 600, int h = 800}) =>
      'https://picsum.photos/seed/$seed/$w/$h';

  /// A specific, curated Unsplash photo by its id (the part after `photo-`),
  /// cropped to the requested size — used for the closet's real garment images.
  static String unsplash(String id, {int w = 600, int h = 800}) =>
      'https://images.unsplash.com/photo-$id?w=$w&h=$h&fit=crop&auto=format&q=70';

  /// Keyword-matched photo (LoremFlickr) so demo images relate to the content,
  /// e.g. fashion('blazer,camel', lock: 2). `lock` keeps the same image each load.
  static String fashion(String keywords, {required int lock, int w = 600, int h = 800}) =>
      'https://loremflickr.com/$w/$h/$keywords?lock=$lock';

  /// A clearly-distinct "generated result" placeholder for Try-On.
  static String tryOnResult(String seed) =>
      'https://picsum.photos/seed/tryon-$seed/720/960';

  static String avatar(String seed) =>
      'https://picsum.photos/seed/avatar-$seed/200/200';
}
