// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => '.NET Packages';

  @override
  String get searchHint => 'Search packages...';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String nothingFoundFor(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get resetSearch => 'Reset search';

  @override
  String get packageDetails => 'Package Details';

  @override
  String error(String error) {
    return 'Error: $error';
  }

  @override
  String get networkError => 'No internet connection';

  @override
  String serverError(int code) {
    return 'Server error ($code)';
  }

  @override
  String get unknownError => 'Unknown error';

  @override
  String get retry => 'Retry';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get availableVersions => 'Available Versions';

  @override
  String showAllVersions(int count) {
    return 'Show all ($count)';
  }

  @override
  String get showLessVersions => 'Show less';

  @override
  String get savedData => 'Showing saved data';

  @override
  String get favorites => 'Favorites';

  @override
  String get favoritesEmpty => 'No favorite packages yet';

  @override
  String get favoritesLoadFailed => 'Could not load favorites';

  @override
  String get favoritesSaveFailed => 'Could not update favorites';

  @override
  String get selectPackage => 'Select a package';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get exportFavorites => 'Export favorites';

  @override
  String exportSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String exportDownloaded(String filename) {
    return 'Download started: $filename';
  }

  @override
  String get exportUnsupported => 'File export is unavailable on this platform';

  @override
  String get exportFailed => 'Could not export favorites';

  @override
  String get changeTheme => 'Change theme';

  @override
  String get changeLanguage => 'Change language';
}
