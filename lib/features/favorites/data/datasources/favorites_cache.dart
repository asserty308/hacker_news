import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

const kFavoriteSavedAt = 'savedAt';

/// The local datasource for stories marked as favorites
class FavoritesCache() {
  static const boxName = 'favorites';

  final _box = Hive.box(boxName);

  /// Adds a story to the favorites box.
  Future<void> add(ItemModel item) {
    final existing = _box.get(item.id);
    final savedAt = existing is Map ? existing[kFavoriteSavedAt] : null;
    return _box.put(item.id, {
      ...item.toJSON(),
      kFavoriteSavedAt: savedAt ?? DateTime.now().microsecondsSinceEpoch,
    });
  }

  /// Removes the story with the given [id] from the favorites box.
  Future<void> remove(int id) => _box.delete(id);

  /// Check whether the story with the given [id] is inside the favorites box.
  bool contains(int id) => _box.containsKey(id);

  /// Returns all entries inside the favorites box.
  Iterable get allItems => _box.values;
}
