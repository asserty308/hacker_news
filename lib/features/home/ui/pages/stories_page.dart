import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/core/ui/navigation/extensions/navigation_context.dart';
import 'package:hacker_news/features/favorites/di/providers.dart';
import 'package:hacker_news/features/home/constants.dart';
import 'package:hacker_news/features/home/di/providers.dart';
import 'package:hacker_news/features/home/ui/blocs/favorites/favorites_cubit.dart';
import 'package:hacker_news/features/home/ui/blocs/top_stories/top_stories_cubit.dart';
import 'package:hacker_news/features/home/ui/widgets/animated_segmented_button.dart';
import 'package:hacker_news/features/home/ui/widgets/favorites_listview.dart';
import 'package:hacker_news/features/home/ui/widgets/topstories_listview.dart';
import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class const StoriesPage({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<StoriesPage> createState() => _TopStoriesPageState();
}

class _TopStoriesPageState() extends AppConsumerState<StoriesPage> {
  final _topController = PageController();
  final _favoritesController = PageController();
  final _horizontalController = PageController();
  int _tab = 0;
  int _topPage = 0;
  int _favoritesPage = 0;
  bool _showSwipeHint = false;
  bool _swipeHintDismissed = false;
  bool _refreshing = false;

  PageController get _activeController =>
      _tab == 0 ? _topController : _favoritesController;
  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : kPageAnimationDuration;

  @override
  void initState() {
    super.initState();
    _loadSwipeHint();
  }

  Future<void> _loadSwipeHint() async {
    final seen = await ref.read(readerPreferencesProvider).hasSeenSwipeHint();
    if (mounted && !_swipeHintDismissed) setState(() => _showSwipeHint = !seen);
  }

  @override
  void dispose() {
    _topController.dispose();
    _favoritesController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = ref.watch(topStoriesCubitProvider);
    final favorites = ref.watch(favoritesCubitProvider);
    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _moveVertical(-1),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _moveVertical(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _selectTab(0),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _selectTab(1),
        },
        child: Focus(
          autofocus: true,
          child: SafeArea(
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: PageView(
                    controller: _horizontalController,
                    onPageChanged: (index) => setState(() => _tab = index),
                    children: [
                      TopstoriesListView(
                        pageController: _topController,
                        topStoriesCubit: top,
                        onPageChanged: (page) => _verticalChanged(0, page),
                      ),
                      FavoritesListView(
                        pageController: _favoritesController,
                        onPageChanged: (page) => _verticalChanged(1, page),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<TopStoriesCubit, TopStoriesState>(
                  bloc: top,
                  builder: (context, topState) =>
                      BlocBuilder<FavoritesCubit, FavoritesState>(
                        bloc: favorites,
                        builder: (context, favoritesState) =>
                            _footer(topState, favoritesState),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _compactLargeText =>
      MediaQuery.sizeOf(context).width < 400 &&
      MediaQuery.textScalerOf(context).scale(14) > 21;

  Widget _settingsButton() => IconButton(
    tooltip: context.l10n.settings,
    onPressed: () => context.pushToSettings(),
    icon: const Icon(Icons.settings_outlined),
  );

  Widget _header() => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
    child: Row(
      children: [
        Expanded(
          child: Center(
            child: AnimatedBuilder(
              animation: _horizontalController,
              builder: (context, _) => AnimatedSegmentedButton(
                currentPage: _horizontalController.hasClients
                    ? _horizontalController.page ?? _tab.toDouble()
                    : _tab.toDouble(),
                onPageSelected: _selectTab,
              ),
            ),
          ),
        ),
        if (!_compactLargeText) ...[hGap8, _settingsButton()],
      ],
    ),
  );

  Widget _footer(TopStoriesState top, FavoritesState favorites) {
    final count = _tab == 0
        ? (top is TopStoriesLoaded
              ? top.stories.length +
                    (top.hasMore && !top.isLoadingMore && !top.loadMoreFailed
                        ? 0
                        : 1)
              : 0)
        : (favorites is FavoritesLoaded ? favorites.stories.length : 0);
    final page = _tab == 0 ? _topPage : _favoritesPage;
    final canMove = count > 0;
    final showHint = _showSwipeHint && canMove;
    final hint = Text(
      showHint
          ? (_compactLargeText
                ? context.l10n.scrollToReadHint
                : context.l10n.swipeHint)
          : '',
      textAlign: TextAlign.center,
      style: context.textTheme.bodySmall?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
    final tools = Row(
      children: [
        IconButton(
          tooltip: context.l10n.previousStory,
          onPressed: canMove && page > 0 ? () => _moveVertical(-1) : null,
          icon: const Icon(Icons.keyboard_arrow_up),
        ),
        IconButton(
          tooltip: context.l10n.nextStory,
          onPressed: canMove && page < count - 1
              ? () => _moveVertical(1)
              : null,
          icon: const Icon(Icons.keyboard_arrow_down),
        ),
        if (_compactLargeText) const Spacer() else Expanded(child: hint),
        if (_tab == 0)
          IconButton(
            tooltip: context.l10n.refreshStories,
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          )
        else
          IconButton(
            tooltip: context.l10n.favoritesOverview,
            onPressed:
                favorites is FavoritesLoaded && favorites.stories.isNotEmpty
                ? () => _showFavorites(favorites)
                : null,
            icon: const Icon(Icons.list),
          ),
        if (_compactLargeText) _settingsButton(),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: _compactLargeText && showHint
          ? Column(mainAxisSize: MainAxisSize.min, children: [hint, tools])
          : tools,
    );
  }

  void _verticalChanged(int tab, int page) {
    if (!mounted) return;
    setState(() {
      if (tab == 0) {
        _topPage = page;
      } else {
        _favoritesPage = page;
      }
      if (page > 0 && !_swipeHintDismissed) {
        _swipeHintDismissed = true;
        _showSwipeHint = false;
        unawaited(ref.read(readerPreferencesProvider).markSwipeHintSeen());
      }
    });
  }

  void _selectTab(int tab) {
    if (!_horizontalController.hasClients) return;
    final current = _horizontalController.page ?? _tab.toDouble();
    if ((current - tab).abs() < 0.001) return;
    if (_duration == Duration.zero) {
      _horizontalController.jumpToPage(tab);
      return;
    }
    _horizontalController.animateToPage(
      tab,
      duration: _duration,
      curve: Curves.easeInOut,
    );
  }

  void _moveVertical(int delta) {
    final controller = _activeController;
    if (!controller.hasClients ||
        !controller.position.hasContentDimensions ||
        controller.position.viewportDimension <= 0 ||
        controller.position.isScrollingNotifier.value) {
      return;
    }
    final current = controller.page?.round() ?? 0;
    final maxPage =
        controller.position.maxScrollExtent /
        controller.position.viewportDimension;
    final target = (current + delta).clamp(0, maxPage.round());
    if (target == current) return;
    if (_duration == Duration.zero) {
      controller.jumpToPage(target);
    } else {
      controller.animateToPage(
        target,
        duration: _duration,
        curve: Curves.decelerate,
      );
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    final previousPage = _topPage;
    setState(() => _refreshing = true);
    final cubit = ref.read(topStoriesCubitProvider);
    await cubit.refresh(true);
    if (!mounted) return;
    final current = cubit.state;
    if (current is TopStoriesLoaded && current.loadMoreFailed) {
      final target = previousPage.clamp(0, current.stories.length - 1);
      setState(() {
        _refreshing = false;
        _topPage = target;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _topController.hasClients) {
          _topController.jumpToPage(target);
        }
      });
      return;
    }
    setState(() {
      _refreshing = false;
      _topPage = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _topController.hasClients) _topController.jumpToPage(0);
    });
  }

  Future<void> _showFavorites(FavoritesLoaded favorites) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  context.l10n.favoritesOverview,
                  style: context.textTheme.titleLarge,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: favorites.stories.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(favorites.stories[index].title),
                    onTap: () => Navigator.pop(context, index),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selected != null && _favoritesController.hasClients) {
      _favoritesController.jumpToPage(selected);
    }
  }
}
