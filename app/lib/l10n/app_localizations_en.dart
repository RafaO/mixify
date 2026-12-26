// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loginTagline =>
      'Blend your playlists and favourite artists into one fresh mix.';

  @override
  String get loginButton => 'Continue with Spotify';

  @override
  String get loginConnecting => 'Connecting…';

  @override
  String get loginPremiumNote => 'Playing a mix needs Spotify Premium.';

  @override
  String get loginErrorTitle => 'Couldn\'t log in';

  @override
  String get loginErrorMessage =>
      'We couldn\'t log you in to Spotify. Please check your internet connection and try again.';

  @override
  String get timeRangeTitle => 'Songs added within';

  @override
  String timeRangeLabel(String range) {
    String _temp0 = intl.Intl.selectLogic(
      range,
      {
        'oneMonth': '1 month',
        'threeMonths': '3 months',
        'oneYear': '1 year',
        'other': 'Any time',
      },
    );
    return '$_temp0';
  }

  @override
  String timeRangeDescription(String range) {
    String _temp0 = intl.Intl.selectLogic(
      range,
      {
        'oneMonth': 'added within 1 month',
        'threeMonths': 'added within 3 months',
        'oneYear': 'added within 1 year',
        'other': 'added any time',
      },
    );
    return '$_temp0';
  }

  @override
  String mixSummary(int count, String timeRange) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return '$_temp0 · $timeRange';
  }

  @override
  String savedMixTimeRange(String timeRange) {
    return 'Songs $timeRange';
  }

  @override
  String get includeLikedSongs => 'Include your liked songs';

  @override
  String get likedSongs => 'Liked songs';

  @override
  String get inYourMix => 'In your mix';

  @override
  String get emptyMixTitle => 'Start your mix';

  @override
  String get emptyMixMessage =>
      'Add playlists and artists, and we will blend them.';

  @override
  String get addMusic => 'Add music';

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String get playOnSpotify => 'Play on Spotify';

  @override
  String get preparingMix => 'Preparing your mix…';

  @override
  String get preparingMixNote => 'This can take a few seconds';

  @override
  String get mixPlaying => 'Your mix is playing on Spotify. Enjoy!';

  @override
  String get premiumRequiredTitle => 'Premium required';

  @override
  String get premiumRequiredMessage =>
      'Spotify only lets Premium accounts play a mix.';

  @override
  String get playErrorTitle => 'Couldn\'t start your mix';

  @override
  String get playErrorGeneric => 'There was a problem playing your mix';

  @override
  String playErrorCode(String code) {
    return 'There was a problem playing your mix (error $code)';
  }

  @override
  String playErrorDetails(String details, String code) {
    return 'There was a problem playing your mix: $details (error $code)';
  }

  @override
  String get playErrorOffline =>
      'We couldn\'t reach Spotify. Please check your internet connection.';

  @override
  String get playErrorNoSongs =>
      'It seems we couldn\'t find songs matching your criteria. Please, review them and try again.';

  @override
  String get playErrorNoDevice =>
      'We couldn\'t reach Spotify. Please open the Spotify app and try again.';

  @override
  String get saveMixTitle => 'Save this mix';

  @override
  String get mixNameHint => 'Mix name';

  @override
  String mixSaved(String name) {
    return '\"$name\" is saved';
  }

  @override
  String get saveMixError => 'Couldn\'t save the mix';

  @override
  String get savedMixes => 'Saved mixes';

  @override
  String get noSavedMixesTitle => 'No saved mixes yet';

  @override
  String get noSavedMixesMessage =>
      'Create a mix, then tap the bookmark to keep it here.';

  @override
  String get deleteMixTitle => 'Delete this mix?';

  @override
  String deleteMixMessage(String name) {
    return '\"$name\" will be removed from your saved mixes. Your Spotify playlists will not change.';
  }

  @override
  String deleteMixTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get deleteMixError => 'Couldn\'t delete the mix';

  @override
  String get selectorTitle => 'Add to your mix';

  @override
  String get playlists => 'Playlists';

  @override
  String get artists => 'Artists';

  @override
  String get searchPlaylists => 'Search your playlists';

  @override
  String get searchArtists => 'Search your artists';

  @override
  String get noPlaylists => 'Playlists you create or follow appear here.';

  @override
  String get noArtists => 'Follow artists on Spotify to see them here.';

  @override
  String selectorDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done · $count selected',
      zero: 'Done',
    );
    return '$_temp0';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get listErrorTitle => 'Couldn\'t load this list';

  @override
  String get listErrorMessage =>
      'Check your internet connection and try again.';

  @override
  String get noResultsTitle => 'Nothing here';

  @override
  String noResults(String query) {
    return 'No results for \"$query\".';
  }
}
