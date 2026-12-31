import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/domain/use_cases/show_story_use_case.dart';

ItemModel item(String? url) => ItemModel(
  id: 42,
  type: 'story',
  by: 'author',
  time: 0,
  url: url,
  score: 2,
  title: 'Story',
);

void main() {
  test(
    'self posts have a discussion URL and external posts retain their source',
    () {
      final selfPost = item('  ');
      expect(selfPost.hasExternalUrl, isFalse);
      expect(
        selfPost.realUrl.toString(),
        'https://news.ycombinator.com/item?id=42',
      );
      final external = item(' https://example.org/article ');
      expect(external.hasExternalUrl, isTrue);
      expect(external.realUrl.toString(), 'https://example.org/article');
      expect(external.discussionUrl, selfPost.discussionUrl);
    },
  );

  test('rejects invalid external URLs without calling the platform', () async {
    final opener = ShowStoryUseCase();
    expect(await opener.execute(item('javascript:alert(1)')), isFalse);
    expect(await opener.execute(item('not a url')), isFalse);
  });
}
