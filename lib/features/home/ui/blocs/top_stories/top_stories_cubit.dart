import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:hacker_news/features/home/constants.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/domain/use_cases/get_top_storiy_ids_use_case.dart';
import 'package:hacker_news/features/home/domain/use_cases/load_story_use_case.dart';
import 'package:material_ui/material_ui.dart';

part 'top_stories_state.dart';

class TopStoriesCubit({
  required final GetTopStoriyIdsUseCase getTopStoriyIdsUseCase,
  required final LoadStoryUseCase loadStoryUseCase,
}) extends Cubit<TopStoriesState> {
  this : super(const TopStoriesInitial());

  List<int>? _pendingIds;
  final _stories = <ItemModel>[];
  Future<void>? _operation;

  bool get _hasMore => _pendingIds?.isNotEmpty ?? true;

  /// Prefetches when there are few stories left below the visible page.
  void prefetch(int page) {
    final current = state;
    if (current is TopStoriesLoaded &&
        !current.isLoadingMore &&
        !current.loadMoreFailed &&
        current.hasMore &&
        storyCount - page - 1 <= kStoryPrefetchThreshold) {
      loadNextStories();
    }
  }

  Future<void> loadNextStories() async {
    if (isClosed) return;
    final active = _operation;
    if (active != null) return active;
    if (!_hasMore) return;

    final operation = _load();
    _operation = operation;
    try {
      await operation;
    } finally {
      _operation = null;
    }
  }

  Future<void> _load() async {
    _emitLoading();
    try {
      _pendingIds ??= await _fetchPendingIds();
      if (isClosed) return;

      // Continue through unavailable items until a batch yields stories or fails.
      bool failed = false;
      do {
        final batch = _pendingIds!.take(kStoryBatchSize).toList();
        final results = await Future.wait(batch.map(_loadItem));
        if (isClosed) return;

        for (final result in results) {
          if (result.failed) {
            failed = true;
            continue;
          }
          _pendingIds!.remove(result.id);
          final story = result.story;
          if (story != null) _stories.add(story);
        }
        if (results.any((result) => result.story != null)) break;
      } while (_hasMore && !failed);

      _emitResult(failed: failed);
    } catch (error, stackTrace) {
      logger.e(
        'Error fetching top stories',
        error: error,
        stackTrace: stackTrace,
      );
      _emitResult(failed: true);
    }
  }

  Future<List<int>> _fetchPendingIds() async {
    final ids = await getTopStoriyIdsUseCase.execute();
    final seen = _stories.map((story) => story.id).toSet();
    return ids.toSet().where((id) => !seen.contains(id)).toList();
  }

  Future<({int id, ItemModel? story, bool failed})> _loadItem(int id) async {
    try {
      return (id: id, story: await loadStoryUseCase.execute(id), failed: false);
    } catch (error, stackTrace) {
      logger.e(
        'Error fetching story $id',
        error: error,
        stackTrace: stackTrace,
      );
      return (id: id, story: null, failed: true);
    }
  }

  void _emitLoading() {
    if (_stories.isEmpty) {
      emit(const TopStoriesLoading());
    } else {
      emit(TopStoriesLoaded(_stories, hasMore: true, isLoadingMore: true));
    }
  }

  void _emitResult({required bool failed}) {
    if (isClosed) return;
    if (_stories.isEmpty) {
      emit(failed ? const TopStoriesError() : const TopStoriesEmpty());
    } else {
      emit(
        TopStoriesLoaded(_stories, hasMore: _hasMore, loadMoreFailed: failed),
      );
    }
  }

  /// Fetches a new ranking and appends unseen stories, or starts over.
  Future<void> refresh([bool clearStories = false]) async {
    while (_operation != null) {
      await _operation;
    }
    if (isClosed) return;
    if (clearStories) _stories.clear();
    _pendingIds = null;
    await loadNextStories();
  }

  int get storyCount => _stories.length;
}
