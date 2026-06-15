/// A single line in a packing list.
class PackingItem {
  const PackingItem({
    required this.label,
    this.packed = false,
    this.itemId,
  });

  final String label;
  final bool packed;
  final String? itemId; // links to a ClothingItem when relevant

  PackingItem copyWith({String? label, bool? packed, String? itemId}) {
    return PackingItem(
      label: label ?? this.label,
      packed: packed ?? this.packed,
      itemId: itemId ?? this.itemId,
    );
  }
}

/// Packing list for a trip, grouped under a category heading.
class PackingList {
  const PackingList({
    required this.tripId,
    required this.sections,
  });

  final String tripId;
  final List<PackingSection> sections;

  PackingList copyWith({String? tripId, List<PackingSection>? sections}) {
    return PackingList(
      tripId: tripId ?? this.tripId,
      sections: sections ?? this.sections,
    );
  }
}

class PackingSection {
  const PackingSection({required this.title, required this.items});

  final String title;
  final List<PackingItem> items;

  PackingSection copyWith({String? title, List<PackingItem>? items}) {
    return PackingSection(
      title: title ?? this.title,
      items: items ?? this.items,
    );
  }
}
