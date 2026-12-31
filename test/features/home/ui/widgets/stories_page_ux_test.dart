import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/core/di/providers.dart';
import 'package:hacker_news/core/domain/services/app_info_service.dart';
import 'package:hacker_news/core/ui/app.dart';
import 'package:hacker_news/core/ui/theme/theme.dart';
import 'package:hacker_news/features/favorites/di/providers.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/di/providers.dart';
import 'package:hacker_news/features/home/domain/use_cases/show_story_use_case.dart';
import 'package:hacker_news/features/home/ui/pages/stories_page.dart';
import 'package:hacker_news/features/home/ui/widgets/animated_segmented_button.dart';
import 'package:hacker_news/features/home/ui/widgets/story_page_item.dart';
import 'package:hacker_news/l10n/generated/app_localizations.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/favorites_fixture.dart';
import '../../support/story_fixtures.dart';

class FakeOpenStory() extends Fake implements ShowStoryUseCase {
  bool success = true;
  final opened = <bool>[];
  @override
  Future<bool> execute(ItemModel story, {bool discussion = false}) async {
    opened.add(discussion);
    return success;
  }
}

class FakeAppInfo() extends Fake implements AppInfoService {
  @override
  Future<String> getAppVersion() async => '1.3.6';
}

ItemModel article(
  int id, {
  String? title,
  String? url = 'https://example.org/article',
}) => ItemModel(
  id: id,
  type: 'story',
  by: 'author',
  time: 0,
  url: url,
  score: 124,
  descendants: 56,
  title: title ?? 'Article $id',
);

void main() {
  late MockGetIds ids;
  late MockLoadStory loader;
  late FakeFavoritesRepository repository;
  late FakeOpenStory opener;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ids = MockGetIds();
    loader = MockLoadStory();
    repository = FakeFavoritesRepository();
    opener = FakeOpenStory();
    when(ids.execute()).thenAnswer((_) async => [1, 2, 3]);
    when(loader.execute(any)).thenAnswer(
      (invocation) async =>
          article(invocation.positionalArguments.single as int),
    );
  });

  Future<void> mount(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getTopStoryIdsUseCaseProvider.overrideWithValue(ids),
          loadTopStoriesUseCaseProvider.overrideWithValue(loader),
          favoritesRepoProvider.overrideWithValue(repository),
          showStoryUseCaseProvider.overrideWithValue(opener),
        ],
        child: MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StoriesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'long headline and actions remain accessible at 200 percent text scaling',
    (tester) async {
      const title =
          'What happens when you build a tiny database engine from scratch in Rust?';
      when(loader.execute(1)).thenAnswer((_) async => article(1, title: title));
      await mount(tester, size: const Size(320, 568), scale: 2);
      expect(tester.takeException(), isNull);
      final headline = tester.widget<Text>(find.text(title));
      expect(headline.maxLines, isNull);
      expect(find.text('Read article'), findsNothing);
      await tester.ensureVisible(find.text(title));
      expect(tester.takeException(), isNull);
      final scrollView = find
          .ancestor(
            of: find.text(title),
            matching: find.byType(SingleChildScrollView),
          )
          .first;
      final visibleHeadline = tester
          .getRect(find.text(title))
          .intersect(tester.getRect(scrollView));
      expect(visibleHeadline.isEmpty, isFalse);
      await tester.tapAt(visibleHeadline.center);
      await tester.pump();
      expect(opener.opened, [false]);
      await tester.ensureVisible(find.byTooltip('Share story'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Share story').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('article metadata, explicit discussion action and link error', (
    tester,
  ) async {
    await mount(tester, dark: true);
    expect(find.text('124 points'), findsOneWidget);
    expect(find.text('56 comments'), findsOneWidget);
    await tester.tap(find.byTooltip('Open Hacker News discussion'));
    await tester.pump();
    expect(opener.opened, [true]);
    opener.success = false;
    expect(find.text('Read article'), findsNothing);
    await tester.tap(find.text('Article 1'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open this link. Try again.'), findsOneWidget);
  });

  testWidgets(
    'vertical swipe preserves PageView and hides the first-use hint',
    (tester) async {
      await mount(tester);
      expect(find.text('Swipe up for the next story'), findsOneWidget);
      await tester.drag(
        find.byType(StoryPageItem).first,
        const Offset(0, -550),
      );
      await tester.pumpAndSettle();
      expect(find.text('Article 2'), findsOneWidget);
      expect(find.text('Swipe up for the next story'), findsNothing);
    },
  );

  testWidgets(
    'empty favorites can return through the segment without an extra button',
    (tester) async {
      await mount(tester);
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('No favorites saved'), findsOneWidget);
      expect(find.text('Explore top stories'), findsNothing);
      await tester.tap(find.text('Top Stories'));
      await tester.pumpAndSettle();
      expect(find.text('Article 1'), findsOneWidget);
    },
  );

  testWidgets(
    'favorite toggles animate without snackbars and a failure retains the action',
    (tester) async {
      repository.items[1] = article(1);
      await mount(tester);
      expect(
        tester
            .widget<LottieBuilder>(find.byType(LottieBuilder))
            .controller
            ?.value,
        0.9,
      );
      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester
            .widget<LottieBuilder>(find.byType(LottieBuilder))
            .controller
            ?.value,
        greaterThan(0.9),
      );
      await tester.pumpAndSettle();
      expect(repository.contains(1), isFalse);
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester
            .widget<LottieBuilder>(find.byType(LottieBuilder))
            .controller
            ?.value,
        1.0,
      );
      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester
            .widget<LottieBuilder>(find.byType(LottieBuilder))
            .controller
            ?.value,
        inInclusiveRange(0.38, 0.89),
      );
      await tester.pumpAndSettle();
      expect(repository.contains(1), isTrue);
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester
            .widget<LottieBuilder>(find.byType(LottieBuilder))
            .controller
            ?.value,
        0.9,
      );
      repository.failChanges = true;
      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not update favorites. Try again.'),
        findsOneWidget,
      );
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    },
  );

  testWidgets(
    'keyboard moves the active favorites feed and overview jumps to selected story',
    (tester) async {
      repository.items[1] = article(1);
      repository.items[2] = article(2);
      repository.items[3] = article(3);
      await mount(tester);
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Article 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Article 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Browse favorites'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Article 1').last);
      await tester.pumpAndSettle();
      expect(find.text('Article 1'), findsOneWidget);
    },
  );

  testWidgets('end page offers refresh, and landscape remains usable', (
    tester,
  ) async {
    await mount(tester, size: const Size(844, 390));
    expect(tester.takeException(), isNull);
    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byTooltip('Next story'));
      await tester.pumpAndSettle();
    }
    expect(find.text('You’re all caught up'), findsOneWidget);
    when(ids.execute()).thenAnswer((_) async => [8]);
    await tester.tap(find.text('Refresh stories'));
    await tester.pumpAndSettle();
    expect(find.text('Article 8'), findsOneWidget);
  });

  testWidgets(
    'article actions and navigation have 48-pixel targets on tablet',
    (tester) async {
      await mount(tester, size: const Size(820, 1180));
      for (final label in [
        'Add to favorites',
        'Open Hacker News discussion',
        'Share story',
        'Next story',
        'Refresh stories',
        'Settings',
      ]) {
        final size = tester.getSize(find.byTooltip(label));
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'settings is reachable and includes help, version and a back action',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            getTopStoryIdsUseCaseProvider.overrideWithValue(ids),
            loadTopStoriesUseCaseProvider.overrideWithValue(loader),
            favoritesRepoProvider.overrideWithValue(repository),
            appInfoServiceProvider.overrideWithValue(FakeAppInfo()),
          ],
          child: const MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Reading and navigation'), findsOneWidget);
      expect(find.text('Version 1.3.6'), findsOneWidget);
      expect(find.byTooltip('Back'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Article 1'), findsOneWidget);
    },
  );

  testWidgets(
    'removing the visible favorite keeps the following story without a snackbar',
    (tester) async {
      repository.items[1] = article(1);
      repository.items[2] = article(2);
      await mount(tester);
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Article 2'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Article 1'), findsOneWidget);
      expect(repository.contains(2), isFalse);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets('completed swipe hint remains hidden in a new page session', (
    tester,
  ) async {
    await mount(tester);
    expect(find.text('Swipe up for the next story'), findsOneWidget);
    await tester.tap(find.byTooltip('Next story'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe up for the next story'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await mount(tester);
    expect(find.text('Swipe up for the next story'), findsNothing);
  });

  testWidgets('segmented selection follows the horizontal page animation', (
    tester,
  ) async {
    await mount(tester);
    final segment = find.byType(AnimatedSegmentedButton);
    expect(tester.widget<AnimatedSegmentedButton>(segment).currentPage, 0);
    await tester.tap(find.text('Favorites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<AnimatedSegmentedButton>(segment).currentPage,
      inExclusiveRange(0, 1),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedSegmentedButton>(segment).currentPage, 1);
    expect(find.text('No favorites saved'), findsOneWidget);
    await tester.drag(find.text('No favorites saved'), const Offset(310, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedSegmentedButton>(segment).currentPage, 0);
    expect(find.text('Article 1'), findsOneWidget);
  });

  testWidgets('segmented targets remain accessible with large text', (
    tester,
  ) async {
    await mount(tester, size: const Size(320, 568), scale: 2);
    for (final label in ['Top Stories', 'Favorites']) {
      final button = find
          .ancestor(of: find.text(label), matching: find.byType(TextButton))
          .first;
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    }
    final selected = find.ancestor(
      of: find.text('Top Stories'),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.selected == true,
      ),
    );
    expect(selected, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a second tab tap can reverse a running page transition', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.text('Favorites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final control = find.byType(AnimatedSegmentedButton);
    expect(
      tester.widget<AnimatedSegmentedButton>(control).currentPage,
      inExclusiveRange(0, 0.5),
    );
    await tester.tap(find.text('Top Stories'));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedSegmentedButton>(control).currentPage, 0);
    expect(find.text('Article 1'), findsOneWidget);
  });
}
