part of 'top_stories_cubit.dart';

@immutable
abstract class const TopStoriesState();

class const TopStoriesInitial() extends TopStoriesState;

class const TopStoriesLoading() extends TopStoriesState;

class const TopStoriesLoaded(final List<ItemModel> stories)
    extends TopStoriesState;

class const TopStoriesError() extends TopStoriesState;
