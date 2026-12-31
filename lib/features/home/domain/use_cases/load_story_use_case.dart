import 'package:flutter_core/flutter_core.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/data/repositories/hackernews_repo.dart';

class LoadStoryUseCase({required final HackernewsRepo newsRepo}) {
  /// Loads a story from Hacker News if it is still available.
  Future<ItemModel?> execute(int itemId) async {
    logger.i('Loading top story with id $itemId');

    return newsRepo.getItem(itemId);
  }
}
