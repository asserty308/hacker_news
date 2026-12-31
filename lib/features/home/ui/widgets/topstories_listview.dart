import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/features/home/ui/blocs/top_stories/top_stories_cubit.dart';
import 'package:hacker_news/features/home/ui/widgets/page_view.dart';
import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class const TopstoriesListView({
  super.key,
  required final PageController pageController,
  required final TopStoriesCubit topStoriesCubit,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<TopstoriesListView> createState() => _TopstoriesListviewState();
}

class _TopstoriesListviewState()
    extends AppConsumerState<TopstoriesListView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void onUIReady() {
    super.onUIReady();
    if (mounted && widget.topStoriesCubit.state is TopStoriesInitial) {
      widget.topStoriesCubit.loadNextStories();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return BlocConsumer<TopStoriesCubit, TopStoriesState>(
      bloc: widget.topStoriesCubit,
      listener: (context, state) {
        if (state is TopStoriesLoaded && !state.isLoadingMore) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || widget.topStoriesCubit.state != state) return;
            final controller = widget.pageController;
            final page = controller.hasClients
                ? controller.page?.round() ?? 0
                : 0;
            widget.topStoriesCubit.prefetch(page);
          });
        }
      },
      builder: (context, state) {
        if (state is TopStoriesLoaded) {
          return StoriesPageView(
            stories: state.stories,
            pageController: widget.pageController,
            onPageChanged: widget.topStoriesCubit.prefetch,
            trailingPage: state.loadMoreFailed
                ? _errorWidget
                : state.isLoadingMore
                ? _loadingWidget
                : null,
          );
        }

        if (state is TopStoriesEmpty) {
          return Center(child: Text(context.l10n.emptyTopStories));
        }

        if (state is TopStoriesError) {
          return _errorWidget;
        }

        return _loadingWidget;
      },
    );
  }

  Widget get _loadingWidget => Center(
    child: Column(
      mainAxisAlignment: .center,
      children: [
        const CircularProgressIndicator.adaptive(),
        vGap16,
        Text(context.l10n.storiesLoading, style: context.textTheme.bodyMedium),
      ],
    ),
  );

  Widget get _errorWidget => Center(
    child: Padding(
      padding: const .all(32),
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(Icons.error_outline, size: 48, color: context.colorScheme.error),
          vGap16,
          Text(
            context.l10n.errorLoadingStories,
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          vGap16,
          ElevatedButton(
            onPressed: widget.topStoriesCubit.loadNextStories,
            child: Text(context.l10n.tryAgain),
          ),
        ],
      ),
    ),
  );
}
