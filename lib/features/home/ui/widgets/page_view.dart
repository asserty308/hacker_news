import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/ui/widgets/story_page_item.dart';
import 'package:material_ui/material_ui.dart';

class const StoriesPageView({
  super.key,
  required final List<ItemModel> stories,
  required final PageController pageController,
  final ValueChanged<int>? onPageChanged,
  final Widget? trailingPage,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PageView.builder(
    itemCount: stories.length + (trailingPage == null ? 0 : 1),
    onPageChanged: onPageChanged,
    controller: pageController,
    scrollDirection: Axis.vertical,
    physics: const ClampingScrollPhysics(),
    findChildIndexCallback: (key) {
      if (key is ValueKey<int>) {
        final index = stories.indexWhere((story) => story.id == key.value);
        return index < 0 ? null : index;
      }
      return null;
    },
    itemBuilder: (context, index) {
      if (index == stories.length) return trailingPage!;
      final story = stories[index];
      return Padding(
        key: ValueKey(story.id),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: StoryPageItem(key: ValueKey(story.id), story: story),
      );
    },
  );
}
