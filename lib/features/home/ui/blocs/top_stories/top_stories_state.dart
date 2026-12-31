part of 'top_stories_cubit.dart';

@immutable
abstract class const TopStoriesState();

class const TopStoriesInitial() extends TopStoriesState;

class const TopStoriesLoading() extends TopStoriesState;

// Every loaded state owns an immutable snapshot, so construction cannot be const.
// ignore: prefer_const_constructors_in_immutables
class TopStoriesLoaded(
  List<ItemModel> items, {
  required final bool hasMore,
  final bool isLoadingMore = false,
  final bool loadMoreFailed = false,
}) extends TopStoriesState {
  final List<ItemModel> stories = List.unmodifiable(items);
}

class const TopStoriesEmpty() extends TopStoriesState;

class const TopStoriesError() extends TopStoriesState;
