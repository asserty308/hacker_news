import 'package:hacker_news/features/favorites/data/datasources/favorites_cache.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';

class FavoritesRepository({required final FavoritesCache cache}) {
  Future<void> addStory(ItemModel item) async {
    await cache.add(item);
  }

  Future<void> removeStory(int id) => cache.remove(id);

  bool contains(int id) => cache.contains(id);

  /// Recently saved first. Legacy favorites retain their previous ID ordering.
  List<ItemModel> getAll() {
    final entries = cache.allItems
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList();
    entries.sort((a, b) {
      final aSaved = a[kFavoriteSavedAt] as int? ?? 0;
      final bSaved = b[kFavoriteSavedAt] as int? ?? 0;
      final order = bSaved.compareTo(aSaved);
      if (order != 0) return order;
      return (b['id'] as int).compareTo(a['id'] as int);
    });
    return entries.map(ItemModel.fromJSON).toList();
  }

  Future<void> importStories(List<ItemModel> items) async {
    for (final item in items) {
      await cache.add(item);
    }
  }

  Future<void> clearAll() async {
    final allItems = getAll();
    for (final item in allItems) {
      await cache.remove(item.id);
    }
  }
}
