// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hacker News';

  @override
  String nSecondsAgo(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString seconds ago',
      one: '1 second ago',
    );
    return '$_temp0';
  }

  @override
  String nMinutesAgo(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String nHoursAgo(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String nDaysAgo(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get topStories => 'Top Stories';

  @override
  String get favorites => 'Favorites';

  @override
  String get settings => 'Settings';

  @override
  String get osl => 'Open Source Licenses';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get emptyTopStories => 'No stories available';

  @override
  String get emptyFavoritesHint => 'No favorites saved';

  @override
  String get setToRemoveFromFavorites => 'Story will be removed in 4 seconds';

  @override
  String get undo => 'Undo';

  @override
  String get exportFavorites => 'Export favorites';

  @override
  String get importFavorites => 'Import favorites';

  @override
  String get exportSuccess => 'Favorites exported successfully';

  @override
  String importSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites imported',
      one: '1 favorite imported',
      zero: 'No favorites imported',
    );
    return '$_temp0';
  }

  @override
  String get exportError => 'Error exporting favorites';

  @override
  String get importError => 'Error importing favorites';

  @override
  String get noFavoritesToExport => 'No favorites to export';

  @override
  String get invalidImportFile => 'Invalid import file';

  @override
  String get sourceCode => 'Source Code';

  @override
  String get clearHistoryCacheTileTitle => 'Clear History Cache';

  @override
  String get clearHistoryCacheTileSubtitle =>
      'This will make already seen stories appear again';

  @override
  String get clearHistoryCacheDialogTitle => 'Clear history cache';

  @override
  String get clearHistoryCacheDialogBody =>
      'Do you really want to clear the history cache? Doing this you will get all stories you\'ve already seen again.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get myFavoritesTileTitle => 'My favorites';

  @override
  String get loginButton => 'Login';

  @override
  String get logoutButton => 'Logout';

  @override
  String get loading => 'Loading...';

  @override
  String get errorLoadingStories => 'Error loading stories';

  @override
  String get errorLoadingFavorites => 'Error loading favorites';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get retry => 'Retry';

  @override
  String get networkError => 'Network error. Please check your connection.';

  @override
  String get unexpectedError => 'An unexpected error occurred';

  @override
  String get storiesLoading => 'Loading stories...';

  @override
  String get favoritesLoading => 'Loading favorites...';

  @override
  String get refreshing => 'Refreshing...';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get accessibilityOpenStory => 'Open story';

  @override
  String get accessibilityAddToFavorites => 'Add to favorites';

  @override
  String get accessibilityRemoveFromFavorites => 'Remove from favorites';

  @override
  String get accessibilityShareStory => 'Share story';

  @override
  String get accessibilitySettings => 'Settings';

  @override
  String get accessibilityBackButton => 'Back';

  @override
  String get pageNotFoundTitle => 'Page Not Found';

  @override
  String get pageNotFoundMessage => 'The requested page could not be found.';

  @override
  String get showTopStories => 'Show top stories';

  @override
  String get readArticle => 'Read article';

  @override
  String get readDiscussion => 'Read discussion';

  @override
  String get openDiscussion => 'Open Hacker News discussion';

  @override
  String storyPoints(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String storyComments(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get previousStory => 'Previous story';

  @override
  String get nextStory => 'Next story';

  @override
  String get swipeHint => 'Swipe up for the next story';

  @override
  String get refreshStories => 'Refresh stories';

  @override
  String get favoritesOverview => 'Browse favorites';

  @override
  String get endOfStories => 'You’re all caught up';

  @override
  String get emptyFavoritesDescription =>
      'Tap the heart on a story to save it for later.';

  @override
  String get favoriteChangeFailed => 'Could not update favorites. Try again.';

  @override
  String get openStoryFailed => 'Could not open this link. Try again.';

  @override
  String get shareStoryFailed => 'Could not share this story. Try again.';

  @override
  String get readingHelp => 'Reading and navigation';

  @override
  String get readingHelpDescription =>
      'Swipe up or down to browse stories. Swipe left or right to switch between top stories and favorites. With a keyboard, use the arrow keys. Tap the heart to save a story.';

  @override
  String get storiesTimeout => 'The request took too long. Please try again.';

  @override
  String get storiesRetryDescription => 'Please try again in a moment.';

  @override
  String get scrollToReadHint => 'Scroll to read; use arrows to change stories';
}
