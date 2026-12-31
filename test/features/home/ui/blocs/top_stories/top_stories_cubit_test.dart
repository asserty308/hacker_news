import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/di/providers.dart';
import 'package:hacker_news/features/home/ui/blocs/top_stories/top_stories_cubit.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

import '../../../support/story_fixtures.dart';

void main() {
  late MockGetIds ids;
  late MockLoadStory loader;
  late TopStoriesCubit cubit;
  List<int> loadedIds() =>
      (cubit.state as TopStoriesLoaded).stories.map((item) => item.id).toList();

  setUp(() {
    ids = MockGetIds();
    loader = MockLoadStory();
    when(ids.execute()).thenAnswer((_) async => [1, 2, 3, 4, 5, 6, 7]);
    when(loader.execute(any)).thenAnswer(
      (invocation) async => story(invocation.positionalArguments.single as int),
    );
    cubit = TopStoriesCubit(
      getTopStoriyIdsUseCase: ids,
      loadStoryUseCase: loader,
    );
  });
  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test(
    'concurrent calls share one batch; snapshots and end stay stable',
    () async {
      final pending = Completer<ItemModel?>();
      when(loader.execute(1)).thenAnswer((_) => pending.future);
      final first = cubit.loadNextStories();
      final second = cubit.loadNextStories();
      pending.complete(story(1));
      await Future.wait([first, second]);
      final previous = cubit.state as TopStoriesLoaded;
      expect(loadedIds(), [1, 2, 3, 4, 5]);
      expect(previous.hasMore, isTrue);
      await cubit.loadNextStories();
      expect(loadedIds(), [1, 2, 3, 4, 5, 6, 7]);
      expect(previous.stories.map((item) => item.id), [1, 2, 3, 4, 5]);
      expect(previous.stories.clear, throwsUnsupportedError);
      expect((cubit.state as TopStoriesLoaded).hasMore, isFalse);
      await cubit.loadNextStories();
      verify(ids.execute()).called(1);
      verify(loader.execute(any)).called(7);
    },
  );

  test(
    'successful stories survive partial failure without being requested again',
    () async {
      when(loader.execute(2)).thenThrow(StateError('network'));
      await cubit.loadNextStories();
      expect(loadedIds(), [1, 3, 4, 5]);
      expect((cubit.state as TopStoriesLoaded).loadMoreFailed, isTrue);
      when(loader.execute(2)).thenAnswer((_) async => story(2));
      await cubit.loadNextStories();
      expect(loadedIds(), [1, 3, 4, 5, 2, 6, 7]);
      verify(loader.execute(1)).called(1);
    },
  );

  test(
    'unavailable stories are skipped and empty response is terminal',
    () async {
      when(ids.execute()).thenAnswer((_) async => [1, 2]);
      when(loader.execute(any)).thenAnswer((_) async => null);
      await cubit.loadNextStories();
      expect(cubit.state, isA<TopStoriesEmpty>());
      await cubit.loadNextStories();
      verify(ids.execute()).called(1);
      verify(loader.execute(any)).called(2);
    },
  );

  test('initial failure can be retried', () async {
    when(ids.execute()).thenThrow(StateError('offline'));
    await cubit.loadNextStories();
    expect(cubit.state, isA<TopStoriesError>());
    when(ids.execute()).thenAnswer((_) async => [1]);
    await cubit.loadNextStories();
    expect(loadedIds(), [1]);
  });

  test(
    'refresh fetches fresh IDs, deduplicates and optionally clears',
    () async {
      await cubit.loadNextStories();
      when(ids.execute()).thenAnswer((_) async => [5, 8, 8, 9]);
      await cubit.refresh();
      expect(loadedIds(), [1, 2, 3, 4, 5, 8, 9]);
      await cubit.refresh(true);
      expect(loadedIds(), [5, 8, 9]);
      verify(ids.execute()).called(3);
    },
  );

  test('continues past entirely unavailable batches', () async {
    for (var id = 1; id <= 5; id++) {
      when(loader.execute(id)).thenAnswer((_) async => null);
    }
    await cubit.loadNextStories();
    expect(loadedIds(), [6, 7]);
    expect((cubit.state as TopStoriesLoaded).hasMore, isFalse);
  });

  test('close during a pending load prevents late state emission', () async {
    final pending = Completer<ItemModel?>();
    when(loader.execute(1)).thenAnswer((_) => pending.future);
    final operation = cubit.loadNextStories();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
    pending.complete(story(1));
    await operation;
    expect(cubit.state, isA<TopStoriesLoading>());
  });

  test('refresh waits for an active batch and fetches fresh ranking', () async {
    final pending = Completer<ItemModel?>();
    when(loader.execute(1)).thenAnswer((_) => pending.future);
    final operation = cubit.loadNextStories();
    await Future<void>.delayed(Duration.zero);
    when(ids.execute()).thenAnswer((_) async => [5, 8]);
    final refresh = cubit.refresh();
    pending.complete(story(1));
    await Future.wait([operation, refresh]);
    expect(loadedIds(), [1, 2, 3, 4, 5, 8]);
    verify(ids.execute()).called(2);
  });

  test(
    'provider closes its cubit after the last listener is removed',
    () async {
      final container = ProviderContainer(
        overrides: [
          getTopStoryIdsUseCaseProvider.overrideWithValue(ids),
          loadTopStoriesUseCaseProvider.overrideWithValue(loader),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(topStoriesCubitProvider, (_, _) {});
      final providedCubit = subscription.read();
      expect(providedCubit.isClosed, isFalse);
      subscription.close();
      await container.pump();
      expect(providedCubit.isClosed, isTrue);
    },
  );

  test('network failure identifies connection error and failed refresh retains stories', () async {
    await cubit.loadNextStories();
    final previous = (cubit.state as TopStoriesLoaded).stories;
    when(ids.execute()).thenThrow(http.ClientException('offline'));
    await cubit.refresh(true);
    final state = cubit.state as TopStoriesLoaded;
    expect(state.stories, previous);
    expect(state.loadMoreFailed, isTrue);
    expect(state.failure, TopStoriesFailure.connection);
  });

  test('request timeout exposes specific failure', () async {
    when(ids.execute()).thenThrow(TimeoutException('too long'));
    await cubit.loadNextStories();
    expect((cubit.state as TopStoriesError).failure, TopStoriesFailure.timeout);
  });
}
