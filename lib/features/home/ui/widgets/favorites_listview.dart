import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/features/favorites/di/providers.dart';
import 'package:hacker_news/features/home/ui/blocs/favorites/favorites_cubit.dart';
import 'package:hacker_news/features/home/ui/widgets/page_view.dart';
import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class const FavoritesListView({
  super.key,
  required final PageController pageController,
  final ValueChanged<int>? onPageChanged,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<FavoritesListView> createState() => _FavoritesListViewState();
}

class _FavoritesListViewState()
    extends AppConsumerState<FavoritesListView>
    with AutomaticKeepAliveClientMixin {
  late final _favoritesBloc = ref.read(favoritesCubitProvider);
  int? _visibleStoryId;

  @override
  bool get wantKeepAlive => true;

  @override
  void onUIReady() {
    super.onUIReady();
    _favoritesBloc.loadStories();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return BlocConsumer<FavoritesCubit, FavoritesState>(
      listener: (context, state) {
        if (state is FavoritesLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _favoritesBloc.state != state) return;
            final controller = widget.pageController;
            if (controller.hasClients && state.stories.isNotEmpty) {
              final visibleIndex = state.stories.indexWhere(
                (story) => story.id == _visibleStoryId,
              );
              final page = visibleIndex >= 0
                  ? visibleIndex
                  : (controller.page ?? 0).round().clamp(
                      0,
                      state.stories.length - 1,
                    );
              _visibleStoryId = state.stories[page].id;
              if ((controller.page ?? 0).round() != page) {
                controller.jumpToPage(page);
              }
              widget.onPageChanged?.call(page);
            } else {
              _visibleStoryId = null;
              widget.onPageChanged?.call(0);
            }
          });
        }
      },
      bloc: _favoritesBloc,
      builder: (context, state) {
        if (state is FavoritesLoaded) {
          if (state.stories.isEmpty) {
            return _emptyListHint(context);
          }

          return StoriesPageView(
            stories: state.stories,
            pageController: widget.pageController,
            onPageChanged: (page) {
              if (page < state.stories.length) {
                _visibleStoryId = state.stories[page].id;
              }
              widget.onPageChanged?.call(page);
            },
          );
        }

        if (state is FavoritesError) {
          return _errorWidget(context);
        }

        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                vGap16,
                Text(
                  context.l10n.favoritesLoading,
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyListHint(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.emptyFavoritesHint,
            style: context.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          vGap8,
          Text(
            context.l10n.emptyFavoritesDescription,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );

  Widget _errorWidget(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: context.colorScheme.error),
          vGap16,
          Text(
            context.l10n.errorLoadingFavorites,
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          vGap16,
          ElevatedButton(
            onPressed: _favoritesBloc.loadStories,
            child: Text(context.l10n.tryAgain),
          ),
        ],
      ),
    ),
  );
}
