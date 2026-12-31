import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/favorites/data/datasources/favorites_cache.dart';
import 'package:hacker_news/features/favorites/data/repositories/favorites_repo.dart';
import 'package:hacker_news/features/favorites/domain/use_case/get_favorites_use_case.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../home/support/story_fixtures.dart';

void main() {
  test(
    'sorts recently saved stories and preserves legacy ordering and timestamps',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'hn-favorites-test',
      );
      Hive.init(directory.path);
      final box = await Hive.openBox(FavoritesCache.boxName);
      addTearDown(() async {
        await Hive.close();
        await directory.delete(recursive: true);
      });
      await box.put(100, story(100).toJSON());
      await box.put(90, story(90).toJSON());
      await box.put(5, {...story(5).toJSON(), kFavoriteSavedAt: 100});
      await box.put(3, {...story(3).toJSON(), kFavoriteSavedAt: 200});
      final repo = FavoritesRepository(cache: FavoritesCache());
      await repo.addStory(story(5));
      expect((box.get(5) as Map)[kFavoriteSavedAt], 100);
      final items = GetFavoritesUseCase(favoritesRepository: repo).execute();
      expect(items.map((item) => item.id), [3, 5, 100, 90]);
      await repo.addStory(story(1));
      expect(repo.getAll().first.id, 1);
    },
  );
}
