/// Result of a virtual try-on generation.
class TryOnResult {
  const TryOnResult({
    required this.id,
    required this.resultImageUrl,
    required this.garmentId,
    required this.createdAt,
  });

  final String id;
  final String resultImageUrl;
  final String garmentId;
  final DateTime createdAt;
}
