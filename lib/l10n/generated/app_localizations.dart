import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hacker News'**
  String get appTitle;

  /// No description provided for @nSecondsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second ago} other{{count} seconds ago}}'**
  String nSecondsAgo(num count);

  /// No description provided for @nMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String nMinutesAgo(num count);

  /// No description provided for @nHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String nHoursAgo(num count);

  /// No description provided for @nDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String nDaysAgo(num count);

  /// No description provided for @topStories.
  ///
  /// In en, this message translates to:
  /// **'Top Stories'**
  String get topStories;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @osl.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get osl;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @emptyTopStories.
  ///
  /// In en, this message translates to:
  /// **'No stories available'**
  String get emptyTopStories;

  /// No description provided for @emptyFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'No favorites saved'**
  String get emptyFavoritesHint;

  /// No description provided for @setToRemoveFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Story will be removed in 4 seconds'**
  String get setToRemoveFromFavorites;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @exportFavorites.
  ///
  /// In en, this message translates to:
  /// **'Export favorites'**
  String get exportFavorites;

  /// No description provided for @importFavorites.
  ///
  /// In en, this message translates to:
  /// **'Import favorites'**
  String get importFavorites;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Favorites exported successfully'**
  String get exportSuccess;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No favorites imported} =1{1 favorite imported} other{{count} favorites imported}}'**
  String importSuccess(int count);

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Error exporting favorites'**
  String get exportError;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Error importing favorites'**
  String get importError;

  /// No description provided for @noFavoritesToExport.
  ///
  /// In en, this message translates to:
  /// **'No favorites to export'**
  String get noFavoritesToExport;

  /// No description provided for @invalidImportFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid import file'**
  String get invalidImportFile;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get sourceCode;

  /// No description provided for @clearHistoryCacheTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear History Cache'**
  String get clearHistoryCacheTileTitle;

  /// No description provided for @clearHistoryCacheTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This will make already seen stories appear again'**
  String get clearHistoryCacheTileSubtitle;

  /// No description provided for @clearHistoryCacheDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history cache'**
  String get clearHistoryCacheDialogTitle;

  /// No description provided for @clearHistoryCacheDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to clear the history cache? Doing this you will get all stories you\'ve already seen again.'**
  String get clearHistoryCacheDialogBody;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @myFavoritesTileTitle.
  ///
  /// In en, this message translates to:
  /// **'My favorites'**
  String get myFavoritesTileTitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorLoadingStories.
  ///
  /// In en, this message translates to:
  /// **'Error loading stories'**
  String get errorLoadingStories;

  /// No description provided for @errorLoadingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Error loading favorites'**
  String get errorLoadingFavorites;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get networkError;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get unexpectedError;

  /// No description provided for @storiesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading stories...'**
  String get storiesLoading;

  /// No description provided for @favoritesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading favorites...'**
  String get favoritesLoading;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing...'**
  String get refreshing;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @accessibilityOpenStory.
  ///
  /// In en, this message translates to:
  /// **'Open story'**
  String get accessibilityOpenStory;

  /// No description provided for @accessibilityAddToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get accessibilityAddToFavorites;

  /// No description provided for @accessibilityRemoveFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get accessibilityRemoveFromFavorites;

  /// No description provided for @accessibilityShareStory.
  ///
  /// In en, this message translates to:
  /// **'Share story'**
  String get accessibilityShareStory;

  /// No description provided for @accessibilitySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get accessibilitySettings;

  /// No description provided for @accessibilityBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get accessibilityBackButton;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested page could not be found.'**
  String get pageNotFoundMessage;

  /// No description provided for @showTopStories.
  ///
  /// In en, this message translates to:
  /// **'Show top stories'**
  String get showTopStories;

  /// No description provided for @readArticle.
  ///
  /// In en, this message translates to:
  /// **'Read article'**
  String get readArticle;

  /// No description provided for @readDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Read discussion'**
  String get readDiscussion;

  /// No description provided for @openDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Open Hacker News discussion'**
  String get openDiscussion;

  /// No description provided for @storyPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String storyPoints(int count);

  /// No description provided for @storyComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String storyComments(int count);

  /// No description provided for @previousStory.
  ///
  /// In en, this message translates to:
  /// **'Previous story'**
  String get previousStory;

  /// No description provided for @nextStory.
  ///
  /// In en, this message translates to:
  /// **'Next story'**
  String get nextStory;

  /// No description provided for @swipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe up for the next story'**
  String get swipeHint;

  /// No description provided for @refreshStories.
  ///
  /// In en, this message translates to:
  /// **'Refresh stories'**
  String get refreshStories;

  /// No description provided for @favoritesOverview.
  ///
  /// In en, this message translates to:
  /// **'Browse favorites'**
  String get favoritesOverview;

  /// No description provided for @endOfStories.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up'**
  String get endOfStories;

  /// No description provided for @emptyFavoritesDescription.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a story to save it for later.'**
  String get emptyFavoritesDescription;

  /// No description provided for @favoriteChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update favorites. Try again.'**
  String get favoriteChangeFailed;

  /// No description provided for @openStoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link. Try again.'**
  String get openStoryFailed;

  /// No description provided for @shareStoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share this story. Try again.'**
  String get shareStoryFailed;

  /// No description provided for @readingHelp.
  ///
  /// In en, this message translates to:
  /// **'Reading and navigation'**
  String get readingHelp;

  /// No description provided for @readingHelpDescription.
  ///
  /// In en, this message translates to:
  /// **'Swipe up or down to browse stories. Swipe left or right to switch between top stories and favorites. With a keyboard, use the arrow keys. Tap the heart to save a story.'**
  String get readingHelpDescription;

  /// No description provided for @storiesTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get storiesTimeout;

  /// No description provided for @storiesRetryDescription.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get storiesRetryDescription;

  /// No description provided for @scrollToReadHint.
  ///
  /// In en, this message translates to:
  /// **'Scroll to read; use arrows to change stories'**
  String get scrollToReadHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
