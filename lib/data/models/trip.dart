/// A planned trip with packed outfits.
class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.plannedOutfitIds = const [],
    this.coverImageUrl,
  });

  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> plannedOutfitIds;
  final String? coverImageUrl;

  int get nights => endDate.difference(startDate).inDays;

  Trip copyWith({
    String? id,
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? plannedOutfitIds,
    String? coverImageUrl,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      plannedOutfitIds: plannedOutfitIds ?? this.plannedOutfitIds,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
    );
  }

  @override
  bool operator ==(Object other) => other is Trip && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
