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
  final ValueChanged<int>? onPageChanged,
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
            onPageChanged: (page) {
              widget.topStoriesCubit.prefetch(page);
              widget.onPageChanged?.call(page);
            },
            trailingPage: state.loadMoreFailed
                ? _errorWidget(state.failure ?? TopStoriesFailure.unknown)
                : state.isLoadingMore
                ? _loadingWidget
                : !state.hasMore
                ? _endWidget
                : null,
          );
        }

        if (state is TopStoriesEmpty) {
          return _endWidget;
        }

        if (state is TopStoriesError) {
          return _errorWidget(state.failure);
        }

        return _loadingWidget;
      },
    );
  }

  Widget get _endWidget => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.topStoriesCubit.storyCount == 0
                ? context.l10n.emptyTopStories
                : context.l10n.endOfStories,
            style: context.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          vGap16,
          TextButton(
            onPressed: () async {
              await widget.topStoriesCubit.refresh(true);
              if (!mounted) return;
              final result = widget.topStoriesCubit.state;
              if (result is TopStoriesLoaded && result.loadMoreFailed) return;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                if (widget.pageController.hasClients) {
                  widget.pageController.jumpToPage(0);
                }
                widget.onPageChanged?.call(0);
              });
            },
            child: Text(context.l10n.refreshStories),
          ),
        ],
      ),
    ),
  );

  Widget get _loadingWidget => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator.adaptive(),
          vGap16,
          Text(
            context.l10n.storiesLoading,
            style: context.textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );

  Widget _errorWidget(TopStoriesFailure failure) => Center(
    child: Padding(
      padding: const .all(32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: .center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: context.colorScheme.error,
            ),
            vGap16,
            Text(
              context.l10n.errorLoadingStories,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            vGap8,
            Text(switch (failure) {
              TopStoriesFailure.connection => context.l10n.networkError,
              TopStoriesFailure.timeout => context.l10n.storiesTimeout,
              TopStoriesFailure.unknown => context.l10n.storiesRetryDescription,
            }, textAlign: TextAlign.center),
            vGap16,
            ElevatedButton(
              onPressed: widget.topStoriesCubit.loadNextStories,
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    ),
  );
}
