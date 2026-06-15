import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/mock/mock_data.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/item.dart';
import '../../../data/providers/repository_providers.dart';

/// All closet items (async from the repository).
final closetItemsProvider = FutureProvider<List<ClothingItem>>((ref) {
  return ref.watch(closetRepositoryProvider).getItems();
});

/// A single item by id.
final itemByIdProvider = FutureProvider.family<ClothingItem?, String>((ref, id) {
  return ref.watch(closetRepositoryProvider).getItem(id);
});

/// The current closet filter (search text + a single selected category).
class ClosetFilter {
  const ClosetFilter({this.query = '', this.category});

  final String query;
  final Category? category; // null = "all"

  bool get isEmpty => query.isEmpty && category == null;

  ClosetFilter copyWith({String? query, Category? category, bool clearCategory = false}) {
    return ClosetFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
    );
  }
}

class ClosetFilterNotifier extends Notifier<ClosetFilter> {
  @override
  ClosetFilter build() => const ClosetFilter();

  void setQuery(String value) => state = state.copyWith(query: value);

  /// Select a category, or pass null for "all".
  void selectCategory(Category? c) =>
      state = c == null ? state.copyWith(clearCategory: true) : state.copyWith(category: c);

  void clear() => const ClosetFilter();
}

final closetFilterProvider =
    NotifierProvider<ClosetFilterNotifier, ClosetFilter>(ClosetFilterNotifier.new);

/// Items after applying the active filter (keeps the AsyncValue wrapper).
final filteredClosetProvider = Provider<AsyncValue<List<ClothingItem>>>((ref) {
  final itemsAsync = ref.watch(closetItemsProvider);
  final filter = ref.watch(closetFilterProvider);

  return itemsAsync.whenData((items) {
    final q = filter.query.toLowerCase();
    return items.where((item) {
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          (item.brand?.toLowerCase().contains(q) ?? false) ||
          item.color.toLowerCase().contains(q) ||
          item.styleTags.any((t) => t.toLowerCase().contains(q));
      final matchesCategory = filter.category == null || item.category == filter.category;
      return matchesQuery && matchesCategory;
    }).toList();
  });
});

/// Adds [count] more demo garments from the gallery pool to the closet,
/// simulating an upload. Returns how many were actually added.
Future<int> addDemoItems(WidgetRef ref, int count) async {
  final repo = ref.read(closetRepositoryProvider);
  final pool = MockData.items;
  final current = (ref.read(closetItemsProvider).value ?? const <ClothingItem>[]).length;
  final end = (current + count).clamp(0, pool.length);
  for (var i = current; i < end; i++) {
    await repo.addItem(pool[i]);
  }
  ref.invalidate(closetItemsProvider);
  return end - current;
}
