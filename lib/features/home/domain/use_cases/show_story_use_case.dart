import 'package:flutter_core/flutter_core.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:url_launcher/url_launcher.dart';

class ShowStoryUseCase() {
  Future<bool> execute(ItemModel story, {bool discussion = false}) async {
    try {
      final uri = discussion ? story.discussionUrl : story.realUrl;
      if (uri.scheme != 'https' && uri.scheme != 'http') return false;
      return await launchUrl(uri);
    } catch (error, stackTrace) {
      logger.e('Unable to open story', error: error, stackTrace: stackTrace);
      return false;
    }
  }
}
