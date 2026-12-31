import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/favorites/data/repositories/favorites_repo.dart';
import 'package:hacker_news/features/favorites/di/providers.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/ui/blocs/top_stories/top_stories_cubit.dart';
import 'package:hacker_news/features/home/ui/widgets/topstories_listview.dart';
import 'package:hacker_news/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

import '../../support/story_fixtures.dart';

class MockFavoritesRepository() extends Mock implements FavoritesRepository {
  @override
  bool contains(int? id) =>
      super.noSuchMethod(Invocation.method(#contains, [id]), returnValue: false)
          as bool;
}

void main() {
  late MockGetIds ids;
  late MockLoadStory loader;
  late TopStoriesCubit cubit;
  late PageController controller;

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
    controller = PageController();
  });
  tearDown(() async {
    controller.dispose();
    await cubit.close();
  });

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoritesRepoProvider.overrideWithValue(MockFavoritesRepository()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TopstoriesListView(
              pageController: controller,
              topStoriesCubit: cubit,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
    'prefetches two pages before the end and preserves current page',
    (tester) async {
      await mount(tester);
      await tester.pumpAndSettle();
      expect(find.text('Story 1'), findsOneWidget);
      verifyNever(loader.execute(6));
      controller.jumpToPage(1);
      await tester.pumpAndSettle();
      verifyNever(loader.execute(6));
      controller.jumpToPage(2);
      await tester.pumpAndSettle();
      verify(loader.execute(6)).called(1);
      expect(find.text('Story 3'), findsOneWidget);
      expect(controller.page, 2);
      controller.jumpToPage(6);
      await tester.pumpAndSettle();
      expect(find.text('Story 7'), findsOneWidget);
      expect((cubit.state as TopStoriesLoaded).hasMore, isFalse);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('append error stays in the PageView and retry succeeds', (
    tester,
  ) async {
    when(loader.execute(6)).thenThrow(StateError('offline'));
    await mount(tester);
    await tester.pumpAndSettle();
    controller.jumpToPage(2);
    await tester.pumpAndSettle();
    expect(find.text('Story 3'), findsOneWidget);
    expect((cubit.state as TopStoriesLoaded).loadMoreFailed, isTrue);
    expect(find.byType(PageView), findsOneWidget);
    controller.jumpToPage(6);
    await tester.pumpAndSettle();
    expect(find.text('Try Again'), findsOneWidget);
    when(loader.execute(6)).thenAnswer((_) async => story(6));
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Story 6'), findsOneWidget);
    expect((cubit.state as TopStoriesLoaded).loadMoreFailed, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('initial spinner and retry state, then empty list', (
    tester,
  ) async {
    final pending = Completer<List<int>>();
    when(ids.execute()).thenAnswer((_) => pending.future);
    await mount(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Error loading stories'), findsOneWidget);
    when(ids.execute()).thenAnswer((_) async => []);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('No stories available'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('short initial batch automatically prefetches more stories', (
    tester,
  ) async {
    for (var id = 1; id <= 4; id++) {
      when(loader.execute(id)).thenAnswer((_) async => null);
    }
    await mount(tester);
    await tester.pumpAndSettle();
    expect(find.text('Story 5'), findsOneWidget);
    expect((cubit.state as TopStoriesLoaded).stories.map((item) => item.id), [
      5,
      6,
      7,
    ]);
    verify(loader.execute(6)).called(1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('slow prefetch shows loading page without replacing stories', (
    tester,
  ) async {
    final pending = Completer<ItemModel?>();
    when(loader.execute(6)).thenAnswer((_) => pending.future);
    await mount(tester);
    await tester.pumpAndSettle();
    controller.jumpToPage(2);
    await tester.pump();
    await tester.pump();
    expect(find.text('Story 3'), findsOneWidget);
    expect((cubit.state as TopStoriesLoaded).isLoadingMore, isTrue);
    controller.jumpToPage(5);
    await tester.pump();
    expect(find.text('Loading stories...'), findsOneWidget);
    pending.complete(story(6));
    await tester.pumpAndSettle();
    expect(find.text('Story 6'), findsOneWidget);
    expect(controller.page, 5);
    await tester.pumpWidget(const SizedBox());
  });
}
