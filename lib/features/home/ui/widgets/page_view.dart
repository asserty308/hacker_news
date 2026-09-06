import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/ui/widgets/story_page_item.dart';
import 'package:material_ui/material_ui.dart';

class const StoriesPageView({
  super.key,
  required final List<ItemModel> stories,
  required final PageController pageController,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PageView.builder(
    itemCount: stories.length,
    controller: pageController,
    scrollDirection: Axis.vertical,
    physics: const ClampingScrollPhysics(),
    itemBuilder: (context, index) {
      final story = stories[index];
      return Padding(
        padding: const .all(64),
        child: StoryPageItem(story: story),
      );
    },
  );
}
