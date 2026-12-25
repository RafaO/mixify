import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Blend your playlists and favourite artists into one fresh mix.'**
  String get loginTagline;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Spotify'**
  String get loginButton;

  /// No description provided for @loginConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get loginConnecting;

  /// No description provided for @loginPremiumNote.
  ///
  /// In en, this message translates to:
  /// **'Playing a mix needs Spotify Premium.'**
  String get loginPremiumNote;

  /// No description provided for @loginErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log in'**
  String get loginErrorTitle;

  /// No description provided for @loginErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t log you in to Spotify. Please check your internet connection and try again.'**
  String get loginErrorMessage;

  /// No description provided for @timeRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Songs added within'**
  String get timeRangeTitle;

  /// No description provided for @timeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{range, select, oneMonth{1 month} threeMonths{3 months} oneYear{1 year} other{Any time}}'**
  String timeRangeLabel(String range);

  /// No description provided for @timeRangeDescription.
  ///
  /// In en, this message translates to:
  /// **'{range, select, oneMonth{added within 1 month} threeMonths{added within 3 months} oneYear{added within 1 year} other{added any time}}'**
  String timeRangeDescription(String range);

  /// No description provided for @mixSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source} other{{count} sources}} · {timeRange}'**
  String mixSummary(int count, String timeRange);

  /// No description provided for @savedMixTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Songs {timeRange}'**
  String savedMixTimeRange(String timeRange);

  /// No description provided for @includeLikedSongs.
  ///
  /// In en, this message translates to:
  /// **'Include your liked songs'**
  String get includeLikedSongs;

  /// No description provided for @likedSongs.
  ///
  /// In en, this message translates to:
  /// **'Liked songs'**
  String get likedSongs;

  /// No description provided for @inYourMix.
  ///
  /// In en, this message translates to:
  /// **'In your mix'**
  String get inYourMix;

  /// No description provided for @emptyMixTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your mix'**
  String get emptyMixTitle;

  /// No description provided for @emptyMixMessage.
  ///
  /// In en, this message translates to:
  /// **'Add playlists and artists, and we will blend them.'**
  String get emptyMixMessage;

  /// No description provided for @addMusic.
  ///
  /// In en, this message translates to:
  /// **'Add music'**
  String get addMusic;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeItem(String name);

  /// No description provided for @playOnSpotify.
  ///
  /// In en, this message translates to:
  /// **'Play on Spotify'**
  String get playOnSpotify;

  /// No description provided for @preparingMix.
  ///
  /// In en, this message translates to:
  /// **'Preparing your mix…'**
  String get preparingMix;

  /// No description provided for @preparingMixNote.
  ///
  /// In en, this message translates to:
  /// **'This can take a few seconds'**
  String get preparingMixNote;

  /// No description provided for @mixPlaying.
  ///
  /// In en, this message translates to:
  /// **'Your mix is playing on Spotify. Enjoy!'**
  String get mixPlaying;

  /// No description provided for @premiumRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium required'**
  String get premiumRequiredTitle;

  /// No description provided for @premiumRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Spotify only lets Premium accounts play a mix.'**
  String get premiumRequiredMessage;

  /// No description provided for @playErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start your mix'**
  String get playErrorTitle;

  /// No description provided for @playErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'There was a problem playing your mix'**
  String get playErrorGeneric;

  /// No description provided for @playErrorCode.
  ///
  /// In en, this message translates to:
  /// **'There was a problem playing your mix (error {code})'**
  String playErrorCode(String code);

  /// No description provided for @playErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'There was a problem playing your mix: {details} (error {code})'**
  String playErrorDetails(String details, String code);

  /// No description provided for @playErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Spotify. Please check your internet connection.'**
  String get playErrorOffline;

  /// No description provided for @playErrorNoSongs.
  ///
  /// In en, this message translates to:
  /// **'It seems we couldn\'t find songs matching your criteria. Please, review them and try again.'**
  String get playErrorNoSongs;

  /// No description provided for @playErrorNoDevice.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Spotify. Please open the Spotify app and try again.'**
  String get playErrorNoDevice;

  /// No description provided for @saveMixTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this mix'**
  String get saveMixTitle;

  /// No description provided for @mixNameHint.
  ///
  /// In en, this message translates to:
  /// **'Mix name'**
  String get mixNameHint;

  /// No description provided for @mixSaved.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is saved'**
  String mixSaved(String name);

  /// No description provided for @saveMixError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the mix'**
  String get saveMixError;

  /// No description provided for @savedMixes.
  ///
  /// In en, this message translates to:
  /// **'Saved mixes'**
  String get savedMixes;

  /// No description provided for @noSavedMixesTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved mixes yet'**
  String get noSavedMixesTitle;

  /// No description provided for @noSavedMixesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a mix, then tap the bookmark to keep it here.'**
  String get noSavedMixesMessage;

  /// No description provided for @deleteMixTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this mix?'**
  String get deleteMixTitle;

  /// No description provided for @deleteMixMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your saved mixes. Your Spotify playlists will not change.'**
  String deleteMixMessage(String name);

  /// No description provided for @deleteMixTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteMixTooltip(String name);

  /// No description provided for @deleteMixError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the mix'**
  String get deleteMixError;

  /// No description provided for @selectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to your mix'**
  String get selectorTitle;

  /// No description provided for @playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get playlists;

  /// No description provided for @artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get artists;

  /// No description provided for @searchPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Search your playlists'**
  String get searchPlaylists;

  /// No description provided for @searchArtists.
  ///
  /// In en, this message translates to:
  /// **'Search your artists'**
  String get searchArtists;

  /// No description provided for @noPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists you create or follow appear here.'**
  String get noPlaylists;

  /// No description provided for @noArtists.
  ///
  /// In en, this message translates to:
  /// **'Follow artists on Spotify to see them here.'**
  String get noArtists;

  /// No description provided for @selectorDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Done} other{Done · {count} selected}}'**
  String selectorDone(int count);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @listErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list'**
  String get listErrorTitle;

  /// No description provided for @listErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get listErrorMessage;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get noResultsTitle;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\".'**
  String noResults(String query);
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
