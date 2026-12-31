import 'dart:async';

import 'package:hacker_news/features/favorites/data/repositories/favorites_repo.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:mockito/mockito.dart';

class FakeFavoritesRepository() extends Fake implements FavoritesRepository {
  final items = <int, ItemModel>{};
  bool failChanges = false;
  Completer<void>? pending;

  @override
  bool contains(int id) => items.containsKey(id);

  @override
  List<ItemModel> getAll() => items.values.toList().reversed.toList();

  @override
  Future<void> addStory(ItemModel item) async {
    if (pending != null) await pending!.future;
    if (failChanges) throw StateError('storage failure');
    items[item.id] = item;
  }

  @override
  Future<void> removeStory(int id) async {
    if (pending != null) await pending!.future;
    if (failChanges) throw StateError('storage failure');
    items.remove(id);
  }
}
